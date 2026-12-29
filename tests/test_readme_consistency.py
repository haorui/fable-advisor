"""The README repeats facts that live in other files: the eval cases, how many of
them have a tag, and the plugin version. They are updated by hand, so these tests
fail when a change adds a case or bumps the version and leaves the README behind.
"""
import json
from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
README = " ".join((ROOT / "README.md").read_text(encoding="utf-8").split())
CASES = {path.parent.name: path.read_text(encoding="utf-8")
         for path in (ROOT / "evals").glob("*/prompt.md")}
NUMBERS = ("zero one two three four five six seven eight nine ten eleven twelve "
           "thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty").split()


def tagged(tag):
    """Count the eval cases whose front matter carries the tag."""
    return sum(bool(re.search(rf"^tags: \[.*\b{tag}\b.*\]$", text, re.M)) for text in CASES.values())


class ReadmeConsistencyTest(unittest.TestCase):
    def assert_readme_count(self, pattern, actual):
        """The number word the pattern captures in the README equals the actual count."""
        match = re.search(pattern, README)
        if match is None:
            self.fail(f"README no longer matches {pattern!r}; update this test with the new wording")
        self.assertEqual(match.group(1).lower(), NUMBERS[actual], f"README says {match.group(0)!r}")

    def test_eval_table_lists_every_case(self):
        section = README.split("## Evals", 1)[1].split(" ## ", 1)[0]
        rows = re.findall(r"\| `([a-z0-9-]+)` \|", section)
        self.assertEqual(sorted(rows), sorted(CASES))

    def test_cheap_case_count(self):
        self.assert_readme_count(r"`--tag cheap` runs the (\w+) routing cases", tagged("cheap"))

    def test_decision_case_count(self):
        self.assert_readme_count(r"`--tag decision` the (\w+) decision-skill cases", tagged("decision"))

    def test_judge_scored_grader_count(self):
        judged = sum(bool(re.search(r"^type: llm$", path.read_text(encoding="utf-8"), re.M))
                     for path in (ROOT / "evals").glob("*/graders/*.md"))
        self.assert_readme_count(r"the model behind the (\w+) judge-scored graders", judged)

    def test_always_on_line_case_count(self):
        carrying = sum(bool(re.search(r"^append_system_prompt:", text, re.M)) for text in CASES.values())
        self.assert_readme_count(r"(\w+) of the routing cases carry the always-on line", carrying)

    def test_lineage_ends_at_the_plugin_version(self):
        """Patch releases get no lineage entry, so only major and minor are compared."""
        version = json.loads((ROOT / ".claude-plugin/plugin.json").read_text(encoding="utf-8"))["version"]
        lineage = README.split("**Upstream versions?**", 1)[1]
        last = re.findall(r"→ v(\d+\.\d+)", lineage)[-1]
        self.assertEqual(last, version.rsplit(".", 1)[0])


if __name__ == "__main__":
    unittest.main()
