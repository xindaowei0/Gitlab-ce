# frozen_string_literal: true

Grape::Validations.require_validator(Grape::Validations.build_short_name(::API::Validations::Validators::Absence))
Grape::Validations.require_validator(Grape::Validations.build_short_name(::API::Validations::Validators::FilePath))
Grape::Validations.require_validator(Grape::Validations.build_short_name(::API::Validations::Validators::GitRef))
Grape::Validations.require_validator(Grape::Validations.build_short_name(::API::Validations::Validators::GitSha))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::IntegerNoneAny))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::ArrayNoneAny))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::CheckAssigneesCount))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::UntrustedRegexp))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::EmailOrEmailList))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::IntegerOrCustomValue))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::ProjectPortable))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::BulkImports::DestinationNamespacePath))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::BulkImports::DestinationSlugPath))
Grape::Validations.require_validator(
  Grape::Validations.build_short_name(::API::Validations::Validators::BulkImports::SourceFullPath))
Grape::Validations.require_validator(Grape::Validations.build_short_name(::API::Validations::Validators::Limit))
