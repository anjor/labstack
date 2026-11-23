"""The night shift: fresh headless Claude Code sessions, one block each, until a stop.

It stops at the session cap, when a Blocking question waits for the PI, when STATUS.md says
done, when a session fails, and when a session breaks a guard. A broken guard also writes a
Blocking question. Guards catch honest mistakes and hopeful readings. They do not defend
against a hostile agent: a session can still run code that writes anywhere, and the guards
see only what reaches git.

Every session's transcript goes to .labstack/transcripts/, which git ignores. Nothing here
deletes a transcript.
"""

import datetime as dt
import json
import os
import shutil
import signal
import subprocess
from collections import Counter
from pathlib import Path

from labstack import ROOT
from labstack import study as nb

MAX_SESSIONS = 6  # per night: the PI's cap, counted over the last WINDOW_HOURS
MAX_MINUTES = 40  # per session
WINDOW_HOURS = 12
SETTINGS = Path(__file__).with_name("permissions.json")
AGENT = {"GIT_AUTHOR_NAME": "labstack-agent", "GIT_AUTHOR_EMAIL": "agent@labstack.invalid",
         "GIT_COMMITTER_NAME": "labstack-agent", "GIT_COMMITTER_EMAIL": "agent@labstack.invalid"}
NIGHT = {k: v.replace("agent", "nightshift") for k, v in AGENT.items()}
PI_FILES = {"QUESTION.md", "acceptance.yaml"}  # inside the study, written by the PI only

PROMPT = """\
You are session {sid} of labstack's night shift, working on the study in {study}/.
This is session {k} of at most {n} tonight. It started at {start} UTC.
The night shift ends it at {end} UTC, {minutes} minutes after the start.
Nobody is watching and nobody can answer. Decisions for the PI go in {study}/QUESTIONS.md.
Invoke the labstack:physics-mode skill and run its night-session playbook. Do one block, log it, and commit before you end.
"""


def now() -> dt.datetime:
    return dt.datetime.now(dt.timezone.utc).replace(microsecond=0)


def git(repo: Path, *args: str, env: dict | None = None, check: bool = True) -> str:
    proc = subprocess.run(["git", *args], cwd=repo, env=env, capture_output=True, text=True)
    if check and proc.returncode:
        raise RuntimeError(f"git {' '.join(args)} failed: {proc.stderr.strip()}")
    return proc.stdout.strip()


def commit_all(repo: Path, message: str, identity: dict | None) -> bool:
    """Stage everything and commit it. Returns False when there was nothing to commit."""
    if not git(repo, "status", "--porcelain"):
        return False
    env = {**os.environ, **identity} if identity else None
    git(repo, "add", "-A", env=env)
    git(repo, "commit", "-q", "-m", message, env=env)
    return True


class NightShift:
    def __init__(self, repo: Path, study: Path, max_sessions: int = MAX_SESSIONS,
                 minutes: float = MAX_MINUTES, model: str = "sonnet", claude: str = "claude",
                 stop_on_new_question: bool = False):
        self.repo = repo.resolve()
        self.study_dir = (repo / study).resolve()
        self.study = self.study_dir.relative_to(self.repo).as_posix()
        self.max_sessions, self.minutes, self.model = max_sessions, minutes, model
        self.claude, self.stop_on_new_question = claude, stop_on_new_question
        self.state = self.repo / ".labstack"
        self.transcripts = self.state / "transcripts"
        self.log = self.state / "night.jsonl"

    # ---- the night ---------------------------------------------------------------------

    def run(self) -> str:
        self.transcripts.mkdir(parents=True, exist_ok=True)
        lock = self.state / "night.lock"
        if lock.exists() and pid_alive(int(lock.read_text() or 0)):
            return f"another night shift is running (pid {lock.read_text()})"
        lock.write_text(str(os.getpid()))
        if shutil.which("caffeinate") and not os.environ.get("LABSTACK_NO_CAFFEINATE"):
            subprocess.Popen(["caffeinate", "-is", "-w", str(os.getpid())])  # keep the Mac awake
        try:
            self.snapshot_plugin()
            return self.stop(self.night())
        finally:
            lock.unlink(missing_ok=True)

    def night(self) -> str:
        if problem := self.preflight():
            return problem
        if commit_all(self.repo, "PI: edits before the night shift", None):
            self.record(event="pi-commit", head=self.head())
        if applied := nb.apply_answers(self.study_dir, now().date().isoformat()):
            commit_all(self.repo, f"Record the PI's answers to {', '.join(applied)} in acceptance.yaml", None)
        findings = nb.lint(self.study_dir)
        k = 0
        while True:
            if reason := self.should_stop():
                return reason
            if self.sessions_in_window() >= self.max_sessions:
                return f"session cap: {self.max_sessions} sessions in {WINDOW_HOURS} hours"
            k += 1
            before, branch = self.head(), self.branch()
            asked = {q.qid for q in nb.questions(self.study_dir)}
            sid, rc, timed_out = self.session(k, findings)
            if commit_all(self.repo, f"Night shift: work session {sid} left uncommitted", AGENT):
                self.record(event="leftovers", id=sid)
            if problems := self.guard(before, branch):
                self.write_guard_question(sid, before, problems)
                return f"guard: session {sid} " + "; ".join(problems)
            if rc and not timed_out:
                return f"session {sid} failed with exit code {rc}; see its transcript"
            findings = nb.lint(self.study_dir)
            self.record(event="lint", id=sid, findings=findings)
            new = {q.qid for q in nb.questions(self.study_dir)} - asked
            if self.stop_on_new_question and new:
                return f"new question {', '.join(sorted(new))} (stop on new question)"

    def snapshot_plugin(self) -> None:
        """Copy the plugin to .labstack/plugin and load it from there, for the whole night.

        Claude Code refuses edits inside a loaded plugin's folder. Loading the repo itself
        would block every edit, so sessions load this copy. Tonight's rules stay fixed.
        """
        self.plugin = self.state / "plugin"
        shutil.rmtree(self.plugin, ignore_errors=True)
        for part in (".claude-plugin", "skills", "agents", "domains"):
            shutil.copytree(ROOT / part, self.plugin / part)

    def preflight(self) -> str | None:
        if not shutil.which(self.claude):
            return f"cannot find {self.claude}"
        if git(self.repo, "rev-parse", "--show-toplevel", check=False) != str(self.repo):
            return f"{self.repo} is not the top of a git repo"
        if not (self.study_dir / "STATUS.md").exists() or not (self.study_dir / "QUESTIONS.md").exists():
            return f"{self.study} is not a study folder"
        if self.branch() == "HEAD":
            return "HEAD is detached; check out a branch first"
        dirty = (git(self.repo, "diff", "--name-only", "HEAD").splitlines()
                 + git(self.repo, "ls-files", "--others", "--exclude-standard").splitlines())
        outside = [p for p in dirty if not p.startswith(self.study + "/")]
        if outside:
            return "uncommitted changes outside the study: " + ", ".join(outside[:5])
        return None

    def should_stop(self) -> str | None:
        if blocked := [q.qid for q in nb.questions(self.study_dir) if q.blocking]:
            return f"blocked: {', '.join(blocked)} waits for the PI in {self.study}/QUESTIONS.md"
        if nb.stage(self.study_dir).lower().startswith("done"):
            return "study done: STATUS.md says Stage: done"
        return None

    # ---- one session -------------------------------------------------------------------

    def session(self, k: int, findings: list[str]) -> tuple[str, int, bool]:
        start = now()
        sid = base = "s-" + start.strftime("%Y%m%d-%H%M%S")
        while (self.transcripts / f"{sid}.jsonl").exists():  # never overwrite a transcript
            sid = f"{base}-{int(sid.rsplit('-', 1)[-1]) + 1 if sid != base else 2}"
        end = start + dt.timedelta(minutes=self.minutes)
        prompt = PROMPT.format(sid=sid, study=self.study, k=k, n=self.max_sessions,
                               start=start.strftime("%H:%M"), end=end.strftime("%H:%M"),
                               minutes=round(self.minutes))
        if findings:
            prompt += "\nThe night shift's checks found these problems. Fix them first:\n"
            prompt += "".join(f"- {f}\n" for f in findings)
        cmd = [self.claude, "-p", prompt, "--model", self.model, "--plugin-dir", str(self.plugin),
               "--settings", str(SETTINGS), "--setting-sources", "project",
               "--permission-mode", "acceptEdits", "--permission-prompts", "none",
               "--strict-mcp-config", "--no-chrome", "--output-format", "stream-json", "--verbose"]
        env = {**os.environ, **AGENT, "CLAUDE_CODE_DISABLE_AUTO_MEMORY": "1",
               "ENABLE_CLAUDEAI_MCP_SERVERS": "false", "LABSTACK_SESSION": sid, "LABSTACK_STUDY": self.study}
        for var in ("CLAUDECODE", "CLAUDE_CODE_ENTRYPOINT"):
            env.pop(var, None)
        transcript = self.transcripts / f"{sid}.jsonl"
        self.record(event="session", id=sid, n=k, head=self.head(), transcript=str(transcript))
        print(f"[{start:%H:%M:%S}] session {sid} ({k} of at most {self.max_sessions}) started", flush=True)
        rc, timed_out = run_with_limit(cmd, self.repo, env, transcript, self.minutes * 60)
        (self.repo / ".git" / "index.lock").unlink(missing_ok=True)  # left by a killed git
        for path in (transcript, transcript.with_suffix(".stderr")):
            path.chmod(0o444)
        self.record(event="end", id=sid, rc=rc, timed_out=timed_out, cost_usd=cost(transcript))
        print(f"[{now():%H:%M:%S}] session {sid} ended: exit {rc}{', killed at the time limit' if timed_out else ''}",
              flush=True)
        return sid, rc, timed_out

    # ---- guards ------------------------------------------------------------------------

    def guard(self, before: str, branch: str) -> list[str]:
        """What a session must not do. Each finding stops the night shift."""
        if self.branch() != branch:
            return [f"left branch {branch} for {self.branch()}"]
        if subprocess.run(["git", "merge-base", "--is-ancestor", before, "HEAD"], cwd=self.repo).returncode:
            return ["rewrote history: the start commit is no longer an ancestor of HEAD"]
        problems = []
        prefix = self.study + "/"
        for line in git(self.repo, "diff", "--name-status", "--no-renames", before, "HEAD").splitlines():
            status, path = line.split("\t", 1)
            if not path.startswith(prefix):
                problems.append(f"changed {path}, outside the study (harness, skills or agents)")
                continue
            rel = path[len(prefix):]
            if rel in PI_FILES:
                problems.append(f"changed {path}, which only the PI writes")
            elif (rel.startswith("log/") or rel == "decisions.md") and status != "A" and not rel.endswith(".gitkeep"):
                old = git(self.repo, "show", f"{before}:{path}")
                new = (self.repo / path).read_text().rstrip("\n") if (self.repo / path).exists() else None
                if new is None or not new.startswith(old):
                    problems.append(f"rewrote {path}, which is append-only")
        problems += nb.frozen_violations(self.study_dir)
        problems += self.new_pi_lines(before)
        return problems

    def new_pi_lines(self, before: str) -> list[str]:
        """ANSWER and VETO lines are the PI's words. A session that adds or removes one has spoken for the PI."""
        path = f"{self.study}/QUESTIONS.md"
        old = pi_lines(git(self.repo, "show", f"{before}:{path}", check=False).splitlines())
        new = pi_lines((self.repo / path).read_text().splitlines())
        return ([f"wrote {kind} line in QUESTIONS.md: {text}" for kind, text in new - old]
                + [f"removed {kind} line from QUESTIONS.md: {text}" for kind, text in old - new])

    def write_guard_question(self, sid: str, before: str, problems: list[str]) -> None:
        after = self.head()
        qid = nb.next_qid(self.study_dir)
        text = f"""\
### {qid}. Session {sid} broke a guard. Keep or revert its changes? (night shift, {now().date()})

The night shift stopped after session {sid}, because the session:
{''.join(f'- {p}{chr(10)}' for p in problems)}
The session's commits are {before[:9]}..{after[:9]}. See `git diff {before[:9]} {after[:9]}` and its transcript in `.labstack/transcripts/{sid}.jsonl`.

- (A) Keep the changes. The next night starts from them.
- (B) Revert the session with `git revert --no-edit {before[:9]}..{after[:9]}`, then answer B.
- (C) Revert part of it by hand, then answer C and say what you kept.

Recommendation: (B). Evidence: the list above. A session should never change the harness, your files, a frozen section or the log. Cost: the next session redoes the lost work.
"""
        nb.add_blocking_question(self.study_dir, text)
        commit_all(self.repo, f"Night shift: stop after {sid}, guard question {qid}", NIGHT)

    # ---- records -----------------------------------------------------------------------

    def head(self) -> str:
        return git(self.repo, "rev-parse", "HEAD")

    def branch(self) -> str:
        return git(self.repo, "rev-parse", "--abbrev-ref", "HEAD")

    def record(self, **event) -> None:
        with self.log.open("a") as f:
            f.write(json.dumps({"time": now().isoformat(), "study": self.study, **event}) + "\n")

    def sessions_in_window(self) -> int:
        since = now() - dt.timedelta(hours=WINDOW_HOURS)
        return sum(1 for e in read_log(self.log)
                   if e.get("event") == "session" and dt.datetime.fromisoformat(e["time"]) > since)

    def stop(self, reason: str) -> str:
        self.record(event="stop", reason=reason)
        print(f"[{now():%H:%M:%S}] night shift stopped: {reason}", flush=True)
        return reason


def run_with_limit(cmd: list[str], cwd: Path, env: dict, transcript: Path, seconds: float) -> tuple[int, bool]:
    """Run one session in its own process group. Kill the whole group at the time limit."""
    with transcript.open("w") as out, transcript.with_suffix(".stderr").open("w") as err:
        proc = subprocess.Popen(cmd, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=out,
                                stderr=err, start_new_session=True)
        try:
            return proc.wait(timeout=seconds), False
        except subprocess.TimeoutExpired:
            kill_group(proc)
            return proc.returncode, True
        except BaseException:
            kill_group(proc)
            raise


def kill_group(proc: subprocess.Popen) -> None:
    for sig, wait in ((signal.SIGTERM, 10), (signal.SIGKILL, 5)):
        try:
            os.killpg(proc.pid, sig)
            proc.wait(timeout=wait)
            return
        except ProcessLookupError:
            return
        except subprocess.TimeoutExpired:
            continue


def pi_lines(lines: list[str]) -> Counter:
    """(kind, text) of each ANSWER and VETO line, so a line that moves or gains a bullet is the same line."""
    found: Counter = Counter()
    for line in lines:
        if m := nb.ANSWER_RE.match(line):
            found["an ANSWER", m.group(1).strip()] += 1
        elif m := nb.VETO_RE.match(line):
            found["a VETO", m.group(1).strip()] += 1
    return found


def pid_alive(pid: int) -> bool:
    try:
        os.kill(pid, 0)
        return pid > 0
    except (ProcessLookupError, PermissionError):
        return False


def read_log(path: Path) -> list[dict]:
    return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []


def cost(transcript: Path) -> float | None:
    """The session's cost in dollars, from the result event of its stream-json transcript."""
    for line in reversed(transcript.read_text().splitlines()):
        if '"type":"result"' in line.replace(" ", ""):
            return json.loads(line).get("total_cost_usd")
    return None
