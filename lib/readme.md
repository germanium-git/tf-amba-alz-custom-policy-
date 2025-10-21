# Custom Definitions

The custom defintions of policies, policy sets, assignemnets, archetypes, architecture are made in the lib directory. They are copied to the .azlib/subfolder and override the default ones that are kept inside the other subfolder under .azlib.


## Architecture Definitions

`custom.alz_architecture_definition.json`

Make sure the name is set to "custom"
```JSON
  "name": "custom",
```

Define the structure of the MGs and their parent objects. The names of the archetypes used in the references must alredy exist either `.azlib/archetype_definitions` or they may be introduced as a custom one with <custom_archetype_name>.alz_archetype_definition.json in the `lib/` folder.


## Archetype Definitions

Example `platform.alz_archetype_definition.json` - It defines what policy_assignemenst are to be assigned on the platform MG. The respective built-in policies are referenced as objects from `.azlib` folder. 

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
