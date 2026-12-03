# Quick check

The PI wants one number, one derivation or one paper's result checked, outside any study. Send it to a checker and give the PI the verdict. Write nothing: create no file, edit no file, commit nothing, and keep no notes, in a lab or anywhere else.

1. Pick the checker. A number or a derivation goes to `labstack:critic`. A paper's result, a premise, what a setup forces, a regime or novelty goes to `labstack:referee`.
2. Find the material the PI points at: the paths of the scripts, configs, outputs, notes or paper. Read only enough to point the checker at it.
3. Write the request. Ask what to judge as a neutral question the checker can answer either way. Say `Round 1 of 2`. Give the paths. For the critic, say: "Write your scripts in a folder from `mktemp -d`." Leave out your own reading, and anyone's view of what the answer is.
4. Call the checker with the Agent tool.
5. Answer the PI. Quote the VERDICT line word for word, then give the checker's reasons in a few lines. When the verdict is not SUPPORTED, say what a round 2 would need.
