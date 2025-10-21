# Custom Policy

To get started follow the instructions on how to [deploy AMBA-ALZ pattern with Custom Policies](https://azure.github.io/azure-monitor-baseline-alerts/patterns/alz/HowTo/deploy/Deploy-with-Terraform/#example-of-deploying-with-custom-policy-assignments).

The code enables you not only to deploy custom policies but also allows you to have them assigned to your custom architecture.

The file `custom.alz_architecture_definition.json` referenced in the instructions can be further customized to fit into your management group structure.

## Input parameters

Information about which policies and on what scope they are to be assigned is defined in lib/*.json files

| File Name | Purpose       |
|-----------|---------------|
| *.alz_architecture_definition.json    | Tree of parent/child management groups and their dependencies |
| *.alz_archetype_definition.json       | Defines what policy initiatives to assign to the given MG |


Note: All built-in policies, policy_sets (initiatives), policy_asignments and all their definitions can be found in the .alzlib directory.

With the `custom` deployment only the MGs from `custom.alz_architecture_definition.json` are taken into account, i.e. the other archetypes from .alzlib/archetype_definitions are skipped and excluded when AMBA-ALZ pattern is being applied.

Further information on how to customize lib/*_definition.json files can be found in the [readme.md](lib/readme.md) file.
