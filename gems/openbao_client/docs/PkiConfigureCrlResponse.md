# OpenbaoClient::PkiConfigureCrlResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **allow_expired_cert_revocation** | **Boolean** | If set to true, allows the revocation of expired certificates. | [optional] |
| **auto_rebuild** | **Boolean** | If set to true, enables automatic rebuilding of the CRL | [optional] |
| **auto_rebuild_grace_period** | **String** | The time before the CRL expires to automatically rebuild it, when enabled. Must be shorter than the CRL expiry. Defaults to 12h. | [optional][default to &#39;12h&#39;] |
| **delta_rebuild_interval** | **String** | The time between delta CRL rebuilds if a new revocation has occurred. Must be shorter than the CRL expiry. Defaults to 15m. | [optional][default to &#39;15m&#39;] |
| **disable** | **Boolean** | If set to true, disables generating the CRL entirely. | [optional] |
| **enable_delta** | **Boolean** | Whether to enable delta CRLs between authoritative CRL rebuilds | [optional] |
| **expiry** | **String** | The amount of time the generated CRL should be valid; defaults to 72 hours | [optional][default to &#39;72h&#39;] |
| **ocsp_disable** | **Boolean** | If set to true, ocsp unauthorized responses will be returned. | [optional] |
| **ocsp_expiry** | **String** | The amount of time an OCSP response will be valid (controls the NextUpdate field); defaults to 12 hours | [optional][default to &#39;1h&#39;] |

## Example

```ruby
require 'openbao_client'

instance = OpenbaoClient::PkiConfigureCrlResponse.new(
  allow_expired_cert_revocation: null,
  auto_rebuild: null,
  auto_rebuild_grace_period: null,
  delta_rebuild_interval: null,
  disable: null,
  enable_delta: null,
  expiry: null,
  ocsp_disable: null,
  ocsp_expiry: null
)
```

