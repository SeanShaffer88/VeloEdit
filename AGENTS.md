<!-- toolbox-contract:begin -->
## Toolbox handoff

Use the [shared Toolbox guide](https://github.com/SeanShaffer88/aitools/blob/main/docs/LOCAL-TOOLBOX.md) before planning a build, test, package check, or release check. Use the project's own instructions and pinned tool versions first.

- On a configured Windows workbench, run the local Toolbox status check and use the relevant Headroom preflight before a large job. For GateRunner, preview the project gate, review its commands and checkout, then run the reviewed gate. Without the workbench, use the same repository-native commands and report which Toolbox checks were not run.
- Delegate only named, reviewed checks. Pass the checkout and revision, the files or fixture, the expected result, and the evidence to return. Use Toolbox handoff for supported offline evidence checks. Do not give another worker release, publish, credential, or cleanup authority through a handoff.
- Reuse PublishPilot for release-file verification, PortableProfiles for portable launcher checks, and the project's documented tools for native tests. A helper result is evidence for that check only; it cannot waive any required project or release gate.
<!-- toolbox-contract:end -->
