# Testing and validation

These are patterns observed in the local repository. Inspect the affected
implementation and neighboring tests before adding an API or changing behavior.

## Change workflow

1. Trace the public constructor, resolution/build path, shared helpers and
   tests for the component. Identify which source version is being modified.
2. Prefer a small change in the existing responsibility boundary. Update
   directly dependent call sites and both README languages and changelog when
   the public behavior or API changes.
3. Add focused tests in the relevant `test/` component file for changed
   behavior, edge constraints and backward compatibility. Tests commonly use
   `testWidgets`, controlled view sizes and `addTearDown` to restore them.
   Add or adjust the relevant screen in `example/` when needed.
4. Format changed Dart files with `dart format <paths>`, analyze the affected
   files with `flutter analyze <paths>`, and run focused tests with
   `flutter test test/...`. Escalate to `flutter analyze` and `flutter test`
   for broader changes. Run commands from the correct package root; the
   example has its own `pubspec.yaml`.

Do not treat analyzer warnings in unrelated code as evidence that the new
behavior is correct or broken: report them separately and avoid unrelated
fixes.
