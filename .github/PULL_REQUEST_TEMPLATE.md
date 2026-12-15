<!--
    Thanks for contributing to ThreeSwift.

    Keep the description focused: state the problem, what you changed, and how
    you verified it. Replace the placeholder text below and mark completed
    items with x.
-->

## Summary

<!-- One sentence describing the change. -->

## Motivation

<!-- What problem does this solve? Link issues or discussions and include the failing case or use case. -->

## Changes

<!--
    Describe the implementation, public API, documentation, and test changes.
    Call out breaking changes and platform-specific behavior explicitly.
-->

## Testing

<!-- What tests did you add or update? What commands did you run, and on which platforms? -->

- [ ] `make build`
- [ ] `make test`
- [ ] `make lint`
- [ ] `make apple-platforms` (shared code changes)
- [ ] `make snapshot-verify` (rendering changes; inspect changed goldens)
- [ ] `make check`

## Visual changes

<!-- For renderer, UI, or snapshot changes, attach captures or list the inspected golden PNGs. Remove this section if not applicable. -->

## Checklist

- [ ] The PR has one focused purpose and a clear Conventional Commits-style title.
- [ ] Public API and documentation comments are updated, with paired `js` and `swift` examples where the Three.js documentation has an example.
- [ ] Tests cover new and changed behavior, including edge cases and platform-specific paths.
- [ ] macOS and iOS are verified where the change applies, and tvOS/visionOS still compile when touched.
- [ ] API mapping and `CHANGELOG.md` are updated for public API changes.
- [ ] Generated API pages are refreshed with `make docs-api` and `make docs-api-check` passes when public declarations or documentation comments change.
- [ ] No temporary files, generated artifacts, or unrelated formatting changes are included.
