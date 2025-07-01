# frozen_string_literal: true
require 'net/http'
require 'json'

class Consul
  attr_reader :name
  def initialize
    @name = 'consul'
  end
  def spawn_into(docker_context)
    # TODO consul takes port 8600 so can't run concurrently with gdk load balancing with host networking
    # Instead pick a random high port for it
    # TODO consul doesn't seem to bind to UDP port 8600 correctly, but it does bind to tcp 8600
    docker_context.spawn_container(
      name: @name,
      image: 'hashicorp/consul:1.16.1',
      ports: { 8500 => 8500, 8600 => 8600 },
      command: "consul agent -dev -client=0.0.0.0 -recursor=127.0.0.11" # 127.0.0.11 is always docker's dns resolver ip
    )
    self
  end
end
