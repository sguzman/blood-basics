# Blood basics

Keep examples small and independently runnable. Each package lives under `examples/` with a matching namespace and entry in `package.blood`. Include tests for behavior.

Use the compiler pinned in `nix/blood.nix` through `nix develop`. Run `python3 tools/blood_project.py check --all` and `test --all` after changes. Report any checks that could not run. Avoid committing build outputs.

Blood is pre-alpha. Consult the guide for the pinned version before introducing new syntax.
