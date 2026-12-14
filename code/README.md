# Multi-state Flow Decision Diagram (MFDD)

## Overview

This repository contains the MATLAB implementation and input data for the retained
21-component B1-F-1R network case. It includes the six-step MFDD construction
routines, survival-signature extraction utilities, state-scalability validation,
and the unified MFDD-versus-UGF benchmark results.

The former 13-component and 29-component network-size cases have been removed.
The labels `R1` and `R2` appearing in component identifiers such as `X11a_R1`
are internal module names within the retained 21-component network; they are not
separate experiment cases and must remain unchanged.

## Software requirements

- MATLAB R2023b (the code uses MATLAB functions such as `readcell`, `readmatrix`,
  `string`, and `containers.Map`).
- No third-party toolbox is intentionally required by the included core routines.

## Repository structure

```text
MFDD/
├── Config/                 Network/probability input loaders and validation
├── Input/
│   ├── Networks/           21-component topology and d=3 feasible-flow schemes
│   └── ProbabilityModel/   100-hour component probabilities and DP references
├── MFDD_Core/              Six-step MFDD, MDD operations, and signature routines
├── Reliability/             MFDD reliability evaluation and node statistics
├── Results/
│   └── 21Component_UnifiedBenchmark/
│                            Existing MFDD-versus-UGF benchmark CSV results
├── run_21component_mfdd_reliability.m
└── README.md
```

## Quick start: 21-component reliability evaluation

Open MATLAB, set the current folder to this repository root, and run:

```matlab
clear; clc; close all; clear functions;
report = run_21component_mfdd_reliability();
```

The runner reads the 21-component EdgeList, exchangeability types, 1,856 frozen
feasible-flow schemes, and the component state probabilities at 100 h. It then
performs the MFDD construction and evaluates the system reliability for demand
`d = 3`. The probability input and reliability result are cross-checked against
the retained MATLAB probability-model workspace and weighted Transfer-DP CSV.

## Core algorithm files

- `mfdd_step1_generate_feasible_flow_schemes.m`: generation of feasible-flow schemes for the
  supported parallel-component/bottleneck topology.
- `mfdd_step1_generate_feasible_flow_schemes_general_network.m`: generation of feasible-flow schemes
  for a general directed network.
- `mfdd_step2_build_component_mdds.m`: component-level MDD construction.
- `mfdd_step3_and_combine_flow_mdd.m`: AND-combination of component MDDs for one feasible-flow scheme.
- `mfdd_step4_or_merge_demand_mdds.m`: OR-merging of feasible-flow MDDs for a specified demand.
- `mfdd_step5_map_boolean_to_multiterminal.m`: Boolean-to-multiterminal mapping.
- `mfdd_step6_max_merge.m`: MAX-merging across demand-specific diagrams.
- `mfdd_extract_survival_signature.m` and
  `mfdd_extract_generalized_survival_signature.m`: survival-signature extraction.
- `mfdd_enumerate_survival_signature.m`: full-enumeration reference for validation.

The main 21-component reliability runner uses the frozen feasible-flow CSV as
its Step-1 input. The general-network Step-1 routine is retained for users who
want to generate feasible-flow schemes from a network configuration.

## State-scalability validation

To validate the supported 3-, 4-, 5-, and mixed-state test cases, run:

```matlab
validate_state_scalability
```

The 4-state, 5-state, and mixed-state capacity grids in this script are synthetic
stress-test assumptions. They should not be interpreted as measured engineering
parameters unless independently calibrated.

## Input data

- `B1F1R_21Component_EdgeList.csv`: directed network edges, component capacities,
  and structural type IDs.
- `B1F1R_21Component_ExchangeabilityTypes.csv`: exchangeability classes and members.
- `B1F1R_21Component_d3_FeasibleFlowSchemes.csv`: 1,856 feasible-flow schemes for
  demand `d = 3`.
- `ComponentProbabilities_100h.csv`: component-wise state probabilities at 100 h.
- `21Component_ProbabilityModel_Workspace.mat`: MATLAB reference workspace used
  to cross-check component probabilities and the weighted Transfer-DP reliability.
- `WeightedTransferDP_ReliabilityReference.csv`: reference reliability for `d = 3`.

## Outputs

The main runner writes the following files to `Results/`:

- `21Component_MFDD_Reliability.csv`
- `21Component_MFDD_Validation.csv`
- `21Component_MFDD_Workspace.mat`

The folder `Results/21Component_UnifiedBenchmark/` contains the retained
MFDD-versus-UGF comparison, MFDD repeated-run measurements, summary statistics,
and runtime ratio for the 21-component network.

## Interpretation and limitations

- The main reliability runner evaluates the final multi-terminal decision diagram
  directly using component-wise probabilities. It does not call the survival-signature
  extraction functions; those are provided as separate core routines.
- The main runner uses precomputed feasible-flow schemes to reproduce the retained
  benchmark input. The general-network Step-1 function is provided separately.
- The benchmark CSVs are retained results from the original experiment package.
  Re-running the main reliability runner does not regenerate the UGF benchmark.
- The MATLAB scripts were not executed in the current packaging environment.
  Run them in MATLAB R2023b to verify execution time and local resource requirements.

## Citation and license

Add the final article citation and an appropriate license before public release.
The license should be selected only after confirming the relevant institutional,
project, and intellectual-property requirements.
