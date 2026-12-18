# Working on Starpod

This is a Rust 2024 workspace. Use Rust 1.92.0 (`rust-toolchain.toml`) with rustfmt and Clippy. See `docs/DEVELOPMENT.md` for platform libraries and `docs/USER_GUIDE.md` for user-visible behavior. `HANDOVER.md` describes an earlier implementation stage, not the current backlog. Check the manifests, source and `.github/workflows/` before relying on historical build or release notes.

## Change boundaries

- Keep `starpod-core` pure. Configuration precedence belongs in `crates/starpod-core/src/config/mod.rs` and its `tests.rs`. Fetching, parsing and last-good caching belong in `starpod-subscription`; persistence and secret stores belong in `starpod-store`.
- Trace changes through `crates/starpod-app/src/service.rs` and `compose.rs`. Preserve user settings across refreshes and validate candidates before applying them. Use `starpod-engine` for meow process, YAML and controller operations. Keep subscription URLs, authorization headers and controller secrets out of logs, snapshots and test output.
- For UI changes, follow `crates/starpod-ui/ui/bridge.slint` into `crates/starpod-app/src/ui/{mapping,callbacks,runtime}.rs`. Keep application state in Rust and Slint access on the event-loop thread. Check both Slint translations (`crates/starpod-ui/translations/`) and Rust strings (`crates/starpod-app/src/i18n.rs`) when changing copy.
- Android uses `crates/starpod-android`, `android/` and `tools/build-android.sh` (not Gradle). Desktop workspace tests do not verify the VPN service or APK. The packaging script downloads meow unless cached; check `STARPOD_ENGINE_VERSION` when reproducing a build.

## Verification

- For service or configuration changes, run `cargo test -p starpod-app --test central_path`. The default tests use a fake engine and scripted subscriptions. Add a regression case for changed behavior.
- CI checks: `cargo fmt --all --check`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace`.
- Report what actually ran. The ignored real-engine fixture can return successfully without an installed engine; inspect its output with `-- --ignored --nocapture`. Do not run live subscription tests, change system proxy settings or request TUN elevation without explicit approval.
