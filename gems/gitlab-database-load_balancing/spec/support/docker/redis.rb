# frozen_string_literal: true

class Redis
  attr_reader :name

  def initialize
    @name = 'redis'
  end
  def spawn_into(docker_context)
    docker_context.spawn_container(name: @name, image: 'redis:7.2.4-alpine')
    self
  end
end
