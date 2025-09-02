## grape-openapi-generator

WARNING: This gem is currently designed entirely for internal use at GitLab. It is currently not functional, nor used in
production at GitLab.

`grape-openapi-generator` is a tool designed to convert grape-defined REST APIs to OpenAPI 3.1 specifications. It maps API endpoints and response grape entities to an OpenAPI 3.1 compatible specification.

## How to use

To try this out, run GitLab in GDK:

* `rails console` to start the Rails console.
* Run the generator, passing in a single Grape API class: `GrapeOpenapiGenerator.generate(API::Environments)`
* Open the generated JSON file. It should render correctly as an OpenAPI specification.

## Development

* Within the context of GitLab in the GDK, open `gems/grape-openapi-generator` as a separate project within RubyMine (or whichever IDE you prefer).
* Run specs either in the IDE, or using `rake test`.
