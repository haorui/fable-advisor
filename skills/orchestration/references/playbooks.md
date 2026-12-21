# Task playbooks

Read the playbook that matches the task before writing its spec, and copy its steps into the todo list. Each playbook adds steps to the normal flow (spec, lane or direct change, verification, review gate); it does not replace any of them. A task that fits neither playbook follows the normal flow alone.

## Bug fix

A reported wrong behavior, a failing test or command, or an error someone hit.

Step 1 is the architect's, before the spec: the reproduction decides what the spec asks for. Steps 2 to 4 belong to whoever implements, the lane under the spec's Constraints or the architect on a direct change.

1. **Reproduce first, on the real surface.** Before changing code, make the bug happen with a command, a test, or, for behavior that only shows in the running app, the `run` skill. Record the exact input and the wrong output. If it will not reproduce, stop and report what you tried; do not fix a bug you cannot see.
2. **Turn the reproduction into a failing test.** Write the test before the fix and run it to watch it fail for the reported reason, not for an unrelated one. The test encodes the behavior the user expects, so it names that behavior rather than the code path.
3. **Fix the root cause.** Trace the symptom back to the first place the system went wrong and fix it there. A guard, fallback, or catch at the symptom is a fix only when the state it handles is legitimate; otherwise it hides the bug.
4. **Verify the flip.** The new test passes, the original reproduction now gives the right output, and the existing suite still passes.

In the spec: the first acceptance item is the reproduction ("given <input> → <correct output>, which today gives <wrong output>"); the failing-test-first order goes under Constraints; the Verification command runs the new test and the suite. A held-back case for the review is a second input of the same bug class that the reproduction did not use. The test and the fix go in one commit.

## Refactor

A change to structure that must not change behavior: rename, move, extract, inline, split a module.

The architect runs step 1's baseline before the spec. Lanes never commit, so the separation below is done with specs: characterization tests, a mechanical change, and a logical change each get their own spec, in that order, and the architect commits each once it is verified. Steps 2 and 3 belong to whoever implements.

1. **Pin the current behavior before touching the code.** Run the verification (the tests, plus any command or `run` check that covers the code) and keep its output. If coverage of the code you will touch is thin, add characterization tests first that capture what it does today, committed before the refactor starts.
2. **Keep mechanical and logical changes apart.** A pure rename, move, or reformat is one commit; any change in logic is another. Never mix them in one commit, and never mix them in one spec.
3. **Verify the same result.** The same verification gives the same result after the change: the same tests pass, and the same commands give the same output. A behavior difference is a defect in the refactor, not an acceptable side effect.

In the spec: the acceptance list states preserved behavior ("given <input> → same output as before"); the Constraints say no behavior change and no unrelated cleanup; the Verification compares before and after. For the review, a pure internal refactor usually has no black-box surface; say so in the brief, or use characterization outputs as held-back cases.
