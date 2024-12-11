# OpenbaoClient::GetCsrRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **csr** | **String** | Optional PEM-encoded CSR template to use as the basis for the new CSR signed by this key. If not set, an empty CSR is used. | [optional] |
| **version** | **Integer** | Version of the key to use for signing. If the version is set to &#x60;latest&#x60;, or is not set, the current key will be returned | [optional] |

## Example

```ruby
require 'openbao_client'

instance = OpenbaoClient::GetCsrRequest.new(
  csr: null,
  version: null
)
```

