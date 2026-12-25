// Ratchet: raise this to the new floor in any PR that raises coverage. Never
// lower it without the owner's approval (`needs-human`).
const int minimumLineCoveragePercent = 98;

// Paths relative to `lib/`. Only generated code belongs here, with the reason
// in the PR that adds it.
const List<String> excludedFromCoverage = <String>[];
