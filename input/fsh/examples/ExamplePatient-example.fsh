Instance: ExamplePatientExample
InstanceOf: ExamplePatient
Title: "Example Patient"
Description: "A minimal example instance conforming to ExamplePatient."
Usage: #example

* identifier.system = "https://example.org/identifier/patient-id"
* identifier.value = "example-123"
* name.use = #official
* name.family = "Example"
* name.given[0] = "Alex"
* gender = #unknown
* birthDate = "1980-01-01"
