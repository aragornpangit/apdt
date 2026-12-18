# Device evidence-collection policy (not a machine-checked criterion)

This file records **policy-level** practices: they affect experiment quality, but they are a poor fit for mandatory YAML keys — when scenarios differ, forcing one uniform shape only produces fake evidence that "has every field but never ran the experiment". Machine checks guard structural facts only (device matrix, per-AC verdict surface, evidence paths, device window discipline); policy is judged by TM/TE per scenario, and the trade-offs are explained in the test report.

## Collection order (including ABBA)

- Scenarios where the control/treatment arm order is worth running as **ABBA** (or, more generally, a balanced/reversed order): there is a quantity that drifts over time (temperature, battery, cache, network, server load) and the conclusion depends on the "treatment arm vs control arm" difference. In that case write the order into the testplan's `plan.cases[].steps` or `seam`/`precondition`, have TE execute it exactly as written, and record each arm's actual order and timestamps in the report.
- Scenarios where it is not worth it: one-off functional verification, deterministic reproduction of fault injection, static metrics with no time drift. Forcing ABBA there only adds rounds and evidence volume without making the conclusion more credible.
- The decision authority (判定权) rests with TM (orchestration) and DIR (approving the testplan); TE only executes the approved plan and does not change the order on its own.

## Device window and evidence discipline (still hard criteria)

- The device matrix (`device_matrix`) is mandatory at the top level of a device-track plan; each device states `id`/`model`/`os`/`role`/`capability_evidence`.
- A device is executed by only one TE; shared devices occupy I/O serially, and analysis may happen outside the lock.
- Collection results land per ticket under `docs/dev/evidence/`, with evidence paths and commits reviewable; no evidence, no PASS.

## Why this is not a YAML key

`experiment_protocol` (including `order: ABBA`) has been removed from the contract (契约) `verification_readiness.required_protocol`, the schema's `protocol_required`, the templates, the A14 assertion and the negative-control samples: it froze one experiment design into an admission condition for every device scenario, which conflicts with the gate (门) design stance of "structural assertions, never locking content correctness". Historical plans carrying that key are still parseable, but A14 no longer validates its content; new plans do not need to write it.
