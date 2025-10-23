# Custom Policy

To get started follow the instructions on how to [deploy AMBA-ALZ pattern with Custom Policies](https://azure.github.io/azure-monitor-baseline-alerts/patterns/alz/HowTo/deploy/Deploy-with-Terraform/#example-of-deploying-with-custom-policy-assignments).

The code enables you not only to deploy custom policies but also allows you to have them assigned to your custom architecture.

The file `custom.alz_architecture_definition.json` referenced in the instructions can be further customized to fit into your management group structure.

The custom defintions of policies, policy sets, assignemnets, archetypes, architecture are made in the lib directory. They are copied to the .azlib/subfolder and override the default ones that are kept inside the other subfolder under .azlib.


Note: All built-in policies, policy_sets (initiatives), policy_asignments and all their definitions can be found in the .alzlib directory.

Information about which policies and on what scope they are to be assigned is defined in lib/*.json files

| File Name | Purpose       |
|-----------|---------------|
| *.alz_architecture_definition.json    | Tree of parent/child management groups and their dependencies |
| *.alz_archetype_definition.json       | Defines what policy initiatives to assign to the given MG |



## Architecture Definitions

With the `custom` deployment only the MGs from `custom.alz_architecture_definition.json` are taken into account, i.e. the other archetypes from .alzlib/archetype_definitions are skipped and excluded when AMBA-ALZ pattern is being applied.


Make sure the name is set to "custom" in `custom.alz_architecture_definition.json`
```JSON
  "name": "custom",
```

Define the structure of the MGs and their parent objects. The names of the archetypes used in the references must alredy exist either `.azlib/archetype_definitions` or they may be introduced as a custom one with <custom_archetype_name>.alz_archetype_definition.json in the `lib/` folder.


## Archetype Definitions

Example `platform.alz_archetype_definition.json` - It defines what policy_assignemenst are to be assigned on the platform MG. The respective built-in policies are referenced as objects from `.azlib` folder. 



## Policy Set Definitions

Go to policy_set_definitions in `.azlib` directory. Pick the value of the internal name from the policy set definition JSON file for instance `Alerting-Storage.alz_policy_set_definition.json` > "Alerting-Storage"

Check which policies are part of the policy set definition.

Help: Look fof policyDefinitionId and pick the last part 

```JSON
"policyDefinitionId": "/providers/Microsoft.Management/managementGroups/contoso/providers/Microsoft.Authorization/policyDefinitions/Deploy_activitylog_StorageAccount_Delete"
```

The same infromation can be found at where all Policy Initiatives are documented at [AzInitiativeAdvertizer](https://www.azadvertizer.net/azpolicyinitiativesadvertizer_all.html) with the filter for Type set to AMBA

Some of them have been extracted to [AMBA_policy_sets.xlsx](../AMBA_policy_sets.xlsx) to better visualize connections between assignmnets > sets > policies > alerts



## Custom Policy

The policies to be assigned to differnet archetypes do not need to be copied from `.azlib` to the `lib` folder unless the policy needs to be customized. Then after the policy definition is copied from `.azlib` to the `lib` it will override the original version with custom one.


## Custom Parameters

Identify the parameters used in the policy assignemnts and overrride them with a custom value, the example for the assignment `Deploy-AMBA-Storage` can be found below. The parameter `ALZMonitorResourceGroupLocation` gets a differnet value of `westeurope`.

```
  policy_assignments_to_modify = {
    (local.platform_management_group_name) = {
      policy_assignments = {
        Deploy-AMBA-Storage = {
          parameters = {
            ALZMonitorResourceGroupLocation = jsonencode({ value = "westeurope" })
          }
        }
      }
    }
  }
```


## Alerts in policy definitions

The alerts that are deployed through policy assignments can be found in the policy definition files in `.azlib` folder as referenced by the following objects:

- Microsoft.Insights/metricAlerts (Metric alerts)
- Microsoft.Insights/scheduledQueryRules (Log Search alerts)

Try to look up their occurences as shown in the example below showing the alert `agComputeUnits`.

```JSON
        "resources": [
            {
            "name": "[concat(parameters('resourceName'), '-agComputeUnits')]",
            ,,,
            "type": "Microsoft.Insights/metricAlerts"
            }
        ],
```


## Additional Alerts for AMBA Resources

Note: Not all alerts that are available in AMBA database are available automatically out of the box in the built-in policies.

For instance [blobServices - SuccessServerLatency - Metric Alert](https://azure.github.io/azure-monitor-baseline-alerts/services/Storage/storageAccounts/)#blobservices---successserverlatency

The additional alerts may be deployed by policy. Here's how to:

Copy the policy definition from AMBA library and wrap it up into the following structure

```JSON
{
  "name": "Deploy_StorageAccount_SuccessServerLatency_Alert",
  "properties": {
    "description": "Policy to audit/deploy Automation Account TotalJob Alert",
    "displayName": "Deploy Azure Monitor Baseline Alerts (AMBA-ALZ) - Storage storageAccounts blobServices SuccessServerLatency",
    "metadata": {
      "_deployed_by_amba": "True",
      "alzCloudEnvironments": [
        "AzureCloud"
      ],
      "category": "Automation",
      "source": "https://github.com/Azure/azure-monitor-baseline-alerts/",
      "version": "1.2.2"
    },
    "mode": "All",
    ....<<<<<<  Paste the policy here 

    }
  }
}
```
And finally save it to a document *.alz_policy_definition.json in the lib folder i.e. Deploy_StorageAccount_SuccessServerLatency_Alert.alz_policy_definition.json

The policy definition needs to be assigned to an archetype to heve Terraform create it.

```JSON
  "policy_definitions": [
    "Deploy_StorageAccount_Availability_Alert",
    "Deploy_activitylog_StorageAccount_Delete",
    "Deploy_StorageAccount_SuccessServerLatency_Alert"
  ],
```

The polcy definition is not enough to have the alert created though.
The additional steps to create policy sets and policy assignments have not been tested yet and remain undocumented.

The custom policy gets created but it is not effective until a policy assignment ic created.

![policy](pictures/Deploy_StorageAccount_SuccessServerLatency_Alert.png)
