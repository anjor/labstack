# Dates for the fixture labs. Source it: it defines dated, day, commit_at,
# story_view and story_link.
#
# The fixtures are written in one calendar, the story's. In it every case runs
# on Thursday 3 December 2026, the day before Friday 4 December, the Report by
# date of 01-ion-acoustic's first assignment.
# The student reads today's date from the real clock, so these functions move
# the whole story until its 3 December is the day of the run. A case then sees
# the same week on any day it runs, under other dates and weekday names.
#
# Only the story moves: dates in November and December 2026, and weekday names.
# A date from anywhere else, such as a published paper's, stays as it is.
#
# EVAL_DAY_SHIFT=<n> makes the day of the run n days after today, to show that
# no fixture or grader holds a fixed date. claude plugin eval runs a scaffold
# with none of your environment, so for an eval run write n into
# evals/lib/day-shift instead, and delete the file afterwards.

_dates_lib="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

read -r -d '' _dates_py <<'PY' || true
import datetime as dt
import os
import re
import sys

lib, mode, args = sys.argv[1], sys.argv[2], sys.argv[3:]
STORY_TODAY = dt.date(2026, 12, 3)
MONTHS = ["January", "February", "March", "April", "May", "June", "July",
          "August", "September", "October", "November", "December"]
WEEKDAYS = ["Mon", "Tues", "Wednes", "Thurs", "Fri", "Satur", "Sun"]

extra = os.environ.get("EVAL_DAY_SHIFT")
if not extra and os.path.exists(os.path.join(lib, "day-shift")):
    extra = open(os.path.join(lib, "day-shift")).read().strip()
shift = dt.date.today() + dt.timedelta(days=int(extra or 0)) - STORY_TODAY

STORY = re.compile(
    r"(?<!\d)2026-(1[12])-(\d\d)(?!\d)"
    r"|(?<!\d)(\d{1,2}) (November|December)\b( 2026\b)?"
    r"|\b(Mon|Tues|Wednes|Thurs|Fri|Satur|Sun)day(s?)\b")


def move(m):
    if m.group(1):
        return (dt.date(2026, int(m.group(1)), int(m.group(2))) + shift).isoformat()
    if m.group(3):
        d = dt.date(2026, MONTHS.index(m.group(4)) + 1, int(m.group(3))) + shift
        year = " %d" % d.year if m.group(5) else ""
        return "%d %s%s" % (d.day, MONTHS[d.month - 1], year)
    n = (WEEKDAYS.index(m.group(6)) + shift.days) % 7
    return WEEKDAYS[n] + "day" + m.group(7)


if mode == "dated":
    sys.stdout.write(STORY.sub(move, sys.stdin.read()))
elif mode == "day":
    print(STORY.sub(move, args[0]))
elif mode == "view":
    study = args[0].rstrip("/")
    for folder, suffixes in (("check-ins", ("", "-2")), ("journal", ("",))):
        day = dt.date(2026, 11, 1)
        while day.year == 2026:
            for suffix in suffixes:
                link = os.path.join(".git/story", study, folder, day.isoformat() + suffix + ".md")
                target = os.path.join(study, folder, (day + shift).isoformat() + suffix + ".md")
                os.makedirs(os.path.dirname(link), exist_ok=True)
                if os.path.lexists(link):
                    os.remove(link)
                os.symlink(os.path.relpath(target, os.path.dirname(link)), link)
            day += dt.timedelta(days=1)
elif mode == "link":
    link = os.path.join(".git/story", args[0])
    os.makedirs(os.path.dirname(link), exist_ok=True)
    if os.path.lexists(link):
        os.remove(link)
    os.symlink(os.path.relpath(STORY.sub(move, args[0]), os.path.dirname(link)), link)
PY

_dates() { python3 -c "$_dates_py" "$_dates_lib" "$@"; } # _dates <mode> [args]

# dated: copies stdin to stdout with every story date moved. Use it once on
# what goes into a file, as in: dated > notes.md <<'EOF'
dated() { _dates dated; }

# day <story date>: the date moved, in the form given, such as 2026-12-04,
# 2026-12-04T10:00:00Z or '4 December'. For file names and commit times.
day() { _dates day "$1"; }

# commit_at <story time> <message>: commits everything, at the story time moved,
# with any story date in the message moved.
commit_at() {
  local when message
  when="$(day "$1")"
  message="$(printf '%s' "$2" | dated)"
  git add -A
  GIT_AUTHOR_DATE="$when" GIT_COMMITTER_DATE="$when" git commit -q -m "$message"
}

# story_view <study folder>: links .git/story/<study>/check-ins/<story date>.md,
# .git/story/<study>/check-ins/<story date>-2.md and
# .git/story/<study>/journal/<story date>.md, for every date in November and
# December 2026, to the file with that date moved. A grader reads a dated file
# through its link, by the date the story gives it.
story_view() { _dates view "$1"; }

# story_link <path as the story dates it>: links .git/story/<path> to the file
# with its date moved, for a dated file outside a study, such as a scouting in
# lab/scouting/.
story_link() { _dates link "$1"; }
