# Local OpenCTI patch series

- **Production anchor:** tag `7.261224.0` / revision `2ed7068f77bafbeeb4636f2132566837907644d6`
- **Fork:** https://github.com/tiagoasousa/opencti
- **Patch branch:** `patches/7.261224` (rebasable; one commit per patch)
- **Vendor branch:** `vendor/7.261224` (pristine upstream tag)

| ID | Commit | Files | Upstream | Why | Remove when |
|----|--------|-------|----------|-----|-------------|
| P1 | `5f752c5` | `client-python/pycti/api/opencti_api_work.py` | #18648 | Non-blocking, serialized Work expectation report (moves GraphQL write off the ack path; reduces Work-doc CAS races) | Upstream merges async/batched Work reporting |
| P2 | `3a893a0` | `opencti-worker/src/worker.py` | #19718 | `WORKER_INCLUDED_QUEUES` / `WORKER_EXCLUDED_QUEUES` comma-substring affinity filter (`queue_allowed` + loop `continue`) | Upstream ships queue filtering/affinity |

## Build

Thin overlay image (stock worker + the two patched files), built on QM150 where
`opencti/worker:7.261224.0` exists:

```bash
OPENCTI_TAG=7.261224.0 ./deploy/worker-overlay/build.sh
# -> opencti/worker:7.261224.0-patched
```

## Backport to a new release

```bash
git fetch upstream --tags
NEW=7.2612xx.0
git checkout -b "vendor/${NEW}" "refs/tags/${NEW}^{commit}"
git checkout -b "patches/${NEW}" "vendor/${NEW}"
git cherry-pick 5f752c5 3a893a0   # resolve conflicts; re-check anchor code
# update this file's SHAs + production anchor, then build/canary per plan
```

If upstream fixes a patch, drop its cherry-pick and note it here.
