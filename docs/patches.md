# Patches

Documentation for VSCodium patches applied on top of VS Code.

---

## active-session-visibility

`00-ui-active-session-visibility.patch` keeps nonarchived running or awaiting-input
sessions visible beyond the workspace group's history limit. Inactive history
keeps its existing limit and ordering. Show More uses the actual hidden count;
expanded history, search, and onboarding reveal behavior are preserved.

The list observes status and archive changes so visibility is refreshed when a
session starts, waits, completes, or is archived. Regression tests are included
in a separate upstream test file, outside the removed bundled-provider tests.

This patch does not enable AI features, restore bundled agent providers, or
change tool approval. It applies only to the retained native Sessions list, not
to extension-owned webviews.

The workbench agent-session widget also retains all active sessions above More,
keeps pinned sessions visible, and restores recent-history fallback when idle.
Repository groups extend their cap for active sessions and count only entries
that remain hidden.

## bounded-summary-refresh

`00-agent-bounded-summary-refresh.patch` coalesces session-summary changes without
postponing an already scheduled 100 ms flush. A continuously updating session
therefore cannot keep another session's resolved input or approval status stale.
The targeted regression lives outside the removed bundled-provider test tree.
No provider is restored or enabled by this patch.

## fix-policies

**Replace `@vscode/policy-watcher` with `@vscodium/policy-watcher`**

VS Code uses `@vscode/policy-watcher` to enforce Group Policy Objects (GPOs) on
Windows. That package reads from:

```
HKLM\SOFTWARE\Policies\Microsoft\<productName>
```

VSCodium forks this into `@vscodium/policy-watcher`, which takes a separate
`vendorName` argument. The `createWatcher()` call becomes:

```ts
createWatcher('VSCodium', this.productName, ...)
```

Because VSCodium sets `product.nameLong = 'VSCodium'` (via `prepare_vscode.sh`),
`this.productName` resolves to `'VSCodium'` at runtime. Therefore, the final
Windows registry key that VSCodium reads policies from is:

```
HKLM\SOFTWARE\Policies\VSCodium\VSCodium\<PolicyName>
```

(or `HKCU\SOFTWARE\Policies\VSCodium\VSCodium\<PolicyName>` for per-user policies)

This differs from VS Code's path (`Microsoft\VSCode`) and is the root cause of
[issue #2714](https://github.com/VSCodium/vscodium/issues/2714) where users mirror
VS Code's registry structure and find their GPOs ignored. Enterprise admins must
use the VSCodium-specific registry path.

### References

- [VSCodium issue #2714](https://github.com/VSCodium/vscodium/issues/2714)
- [VSCodium/policy-watcher — RegistryPolicy.hh](https://github.com/VSCodium/policy-watcher/blob/main/src/windows/RegistryPolicy.hh)
