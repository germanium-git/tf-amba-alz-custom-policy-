# Custom Definitions

The custom defintions of policies, policy sets, assignemnets, archetypes, architecture are made in the lib directory. They are copied to the .azlib/subfolder and override the default ones that are kept inside the other subfolder under .azlib.


## Architecture Definitions

`custom.alz_architecture_definition.json`

Make sure the name is set to "custom"
```JSON
  "name": "custom",
```

Define the structure of the MGs and their parent objects. The names of the archetypes used in the references must alredy exist either `.azlib/archetype_definitions` or they may be introduced as a custom one with <custom_archetype_name>.alz_archetype_definition.json in the `lib/` folder (not tested).


## Archetype Definitions




## Custom Policy