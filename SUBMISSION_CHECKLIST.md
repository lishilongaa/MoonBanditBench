# Submission Checklist

Status as of the current local repository state.

## Competition readiness

- [x] Public-facing README exists and explains the project
- [x] Apache-2.0 license is present
- [x] MoonBit source is organized into a library plus demo entry point
- [x] Tests pass locally with `moon test`
- [x] Demo runs locally with `moon run cmd/main`
- [x] Default branch is `main`
- [x] Git history exists and has multiple focused commits
- [x] MoonBit source scale is reasonable for a competition entry
- [x] Source provenance is documented as original work

## Current numbers

- MoonBit files: 6
- MoonBit lines: 501
- Latest commit: `a5a2b6c`

## Still to do after publishing

- [x] Add the final GitHub repository URL to `README.md`
- [ ] Add the real remote and confirm the remote default branch on GitHub
- [x] Replace the GitHub note in `README.md` with the real repo link
- [ ] Verify both remotes after pushing

## Notes

The project focuses on standard online decision methods:

- epsilon-greedy
- UCB1
- Thompson Sampling
- LinUCB

The implementation was written from scratch in MoonBit for this repository.
