# Multi-state Flow Decision Diagram (MFDD)

## Overview

This repository contains the MATLAB implementation and input data for the retained
21-component B1-F-1R network. The primary entry point constructs a complete
multi-terminal MFDD for system maximum flow and extracts the multi-state Survival
Signature using **two reliability-parameter types**:

- **Type 1 — OrdinaryComponents:** 20 components with identical reliability
  transition parameters and 100-hour state probabilities.
- **Type 2 — ComponentC:** the single component `C`, whose reliability parameters
  and state probabilities differ from the ordinary components.

The 13 groups in `B1F1R_21Component_StructuralGroups.csv` and the EdgeList
`TypeID` column describe structural/parallel-edge input groupings. They are not used as the Survival Signature reliability types.

## Software requirements

- MATLAB R2023b.
- No third-party toolbox is intentionally required by the included core routines.

## Quick start: extract the 21-component Survival Signature

Open MATLAB, set the current folder to the repository root, and run:

```matlab
clear; clc; close all; clear functions;
report = run_21component_mfdd_signature();
```

The runner performs the following operations:

1. Reads the 21-component network and 100-hour reliability model.
2. Identifies the two reliability types from the transition parameters in the
   probability CSV and verifies the 20+1 grouping.
3. Generates all feasible integral flow schemes for demands `d = 1, 2, 3, 4`.
4. Verifies that the generated `d = 3` schemes match the supplied 1,856-row CSV.
5. Builds a Boolean MDD for each demand, maps each demand MDD to a multi-terminal
   MDD, and MAX-merges them into a system maximum-flow MFDD.
6. Uses dynamic aggregation over `(MFDD node, reliability-type state counts)`
   to extract the Survival Signature without enumerating all `3^21` assignments.
7. Reconstructs the `d = 3` reliability from the signature as a validation against
   the retained weighted Transfer-DP reference.

## Survival Signature definition and output

Each component has three states, indexed `0`, `1`, and `2`. The signature state
count vector is ordered as:

```text
[l_ordinary,0, l_ordinary,1, l_ordinary,2, l_C,0, l_C,1, l_C,2]
```

with constraints:

```text
l_ordinary,0 + l_ordinary,1 + l_ordinary,2 = 20
l_C,0 + l_C,1 + l_C,2 = 1
```

The number of possible type-state-count vectors is:

```text
choose(22,2) * choose(3,2) = 231 * 3 = 693
```

The primary runner writes the **exact-state Survival Signature directly**:

- `Results/21Component_SurvivalSignature/21Component_SurvivalSignature_ExactStates.csv`
  — exact system maximum-flow state probabilities `Phi_EQ_0` through `Phi_EQ_4`.
  Each row is a component-type state-count vector, and the five exact-state
  signature values in that row sum to one. Reliability validation is performed
  directly by summing the relevant exact-state columns; a cumulative-signature
  CSV is not generated or saved.
- `Results/21Component_SurvivalSignature/21Component_SurvivalSignature_ReliabilityTypes.csv`
  — explicit mapping of each component to one of the two reliability types and
  its transition parameters/state probabilities.
- `Results/21Component_SurvivalSignature/21Component_SurvivalSignature_Summary.csv`
  — row counts, multiplicity checks, MFDD size, timing (including Boolean construction, terminal mapping, and MAX merge),
  and the `d=3` reliability validation.
- `Results/21Component_SurvivalSignature/21Component_SurvivalSignature_Workspace.mat`
  — MFDD manager, root, signature, type assignment, and validation data.

The expected number of rows is 693. The sum of the configuration multiplicities
across all rows is `3^21 = 10,460,353,203`.

## Repository structure

```text
MFDD/
├── Config/                  Network/probability loaders and input validation
├── Input/
│   ├── Networks/            21-component topology and frozen d=3 schemes
│   └── ProbabilityModel/    100-hour component probabilities and references
├── MFDD_Core/               Six-step MFDD and signature extraction algorithms
├── Reliability/              Optional direct reliability evaluation utilities
├── Results/
│   ├── 21Component_UnifiedBenchmark/
│   └── 21Component_SurvivalSignature/  Generated signature outputs
├── run_21component_mfdd_signature.m
├── run_21component_mfdd_reliability_check.m
└── README.md
```

## Important source files

- `mfdd_step1_generate_feasible_flow_schemes_general_network.m`: enumerates
  integral feasible-flow schemes for each requested demand on a general directed
  network.
- `mfdd_step2_build_component_mdds.m`: constructs component MDDs.
- `mfdd_step3_and_combine_flow_mdd.m`: AND-combines component MDDs for one flow scheme.
- `mfdd_mdd_apply.m`: canonical, memoized AND/OR/MAX operations.
- `mfdd_step5_map_boolean_to_multiterminal.m`: maps successful Boolean terminals to
  their corresponding demand value.
- `mfdd_step6_max_merge.m`: MAX-merges the demand-specific MDDs.
- `mfdd_generate_signature_keys.m`: generates all 693 reliability-type state-count
  vectors for the 20+1 component grouping.
- `mfdd_extract_generalized_survival_signature.m`: extracts and returns the
  exact-state Survival Signature through dynamic aggregation over MFDD nodes
  and state-count vectors.

## Optional direct reliability check

The direct reliability-only runner can be executed separately:

```matlab
report = run_21component_mfdd_reliability_check();
```

It evaluates the single demand `d = 3`; it is not the primary Survival Signature
entry point.

## Input data

- `B1F1R_21Component_EdgeList.csv`: directed edges, capacity levels, and original
  structural TypeIDs.
- `B1F1R_21Component_StructuralGroups.csv`: original structural groupings; these
  are retained as network metadata and are not the two reliability types used for
  Survival Signature extraction.
- `B1F1R_21Component_d3_FeasibleFlowSchemes.csv`: reference set of 1,856 schemes for
  demand `d = 3`, used to verify the general-network Step 1 generator.
- `ComponentProbabilities_100h.csv`: component-wise 100-hour probabilities and
  transition parameters used to identify the two reliability types.
- `21Component_ProbabilityModel_Workspace.mat`: retained probability/reference
  workspace used for input consistency checks.

## Interpretation and assumptions

- The two signature types are justified by identical reliability transition
  parameters and state-probability vectors within the 20 ordinary components, with
  component `C` forming the second type.
- The signature extraction computes the average system performance over all
  component-state assignments with the same type-state counts. The reliability
  reconstruction uses the corresponding independent, identically distributed
  component-state model within each type.
- The `d=1,...,4` demand MDDs are required to retain the full system maximum-flow
  state; a `d=3` Boolean MDD alone is insufficient for the complete signature.
- The generated signature is a single-stage, 100-hour system-structure signature.
  It is not a multi-phase joint survival signature with cross-phase component
  degradation dependence.
- The MATLAB code has been statically reviewed in the packaging environment but
  must be executed in MATLAB R2023b before public release. No MATLAB/Octave runtime
  was available during this modification, so execution-time results are not claimed.

## Citation and license

Add the final article citation and select an appropriate license after confirming
institutional, project, and intellectual-property requirements.
