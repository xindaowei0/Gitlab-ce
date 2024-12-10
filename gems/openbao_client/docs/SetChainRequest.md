# OpenbaoClient::SetChainRequest

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **certificate_chain** | **String** | PEM encoded certificate chain. It should be composed by one or more concatenated PEM blocks and ordered starting from the end-entity certificate. |  |
| **version** | **Integer** | Version of the key to import the certificate chain against. | [optional] |

## Example

```ruby
require 'openbao_client'

instance = OpenbaoClient::SetChainRequest.new(
  certificate_chain: null,
  version: null
)
```

