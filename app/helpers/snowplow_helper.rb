module SnowplowHelper
  def snowplow_attr(*args)
    return {}
  end
end

SnowplowHelper.prepend(EE::SnowplowHelper)
