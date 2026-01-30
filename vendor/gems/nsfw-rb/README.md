# nsfw-rb

NSFW image detection using a pre-trained ONNX model and the ONNX Runtime.

## Attribution

This gem is a fork of [nsfw-rb](https://github.com/mileszim/nsfw-rb) by Miles Zimmerman,
which is a Ruby port of [nsfwjs](https://github.com/infinitered/nsfwjs).

The underlying model is from [nsfw_model](https://github.com/GantMan/nsfw_model) by Gant Laborde.

## Changes from Original

This vendored version includes the following modifications:

1. **Fixed ONNX Runtime compatibility** - Updated `reshape_tensor` method to work with
   onnxruntime gem v0.9+ (the original used a removed `OnnxRuntime::Utils.reshape` method)
2. **Fixed model path resolution** - Model path now correctly resolves relative to the gem

## License

MIT License - See [LICENSE.txt](LICENSE.txt)

Original work Copyright (c) 2021 Miles Zimmerman
Modifications Copyright (c) 2026 GitLab B.V.

## Usage

```ruby
require 'nsfw'

# Check if an image is safe
NSFW::Image.safe?('/path/to/image.jpg')    # => true/false
NSFW::Image.unsafe?('/path/to/image.jpg')  # => true/false

# Get detailed predictions
NSFW::Image.predictions('/path/to/image.jpg')
# => {
#      "neutral"  => 0.90,
#      "drawings" => 0.03,
#      "hentai"   => 0.02,
#      "porn"     => 0.03,
#      "sexy"     => 0.02
#    }
```

## Categories

The model classifies images into 5 categories:

- `neutral` - Safe for work neutral images
- `drawings` - Safe for work drawings (including anime)
- `hentai` - Hentai and pornographic drawings
- `porn` - Pornographic images, sexual acts
- `sexy` - Sexually explicit images, not pornography

## Future Plans

This gem is currently vendored within GitLab. We would like to:

1. Extract this as a standalone gem hosted on GitLab.com under gitlab-org
2. Or contribute these fixes back to the original archived repository

If you are the original author and would like to collaborate, please reach out!
