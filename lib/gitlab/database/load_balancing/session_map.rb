# frozen_string_literal: true

module Gitlab
  module Database
    module LoadBalancing
      class SessionMap
        CACHE_KEY = :gitlab_load_balancer_session_map

        def self.current(db)
          RequestStore[CACHE_KEY] ||= new
          RequestStore[CACHE_KEY].lookup(db)
        end

        def self.current_all
          RequestStore[CACHE_KEY] ||= new
        end

        def self.clear_session
          RequestStore.delete(CACHE_KEY)
        end

        def self.without_sticky_writes(&)
          current_all.ignore_writes(&)
        end

        def initialize
          @session_map = Gitlab::Database::LoadBalancing.each_load_balancer.to_h do |lb|
            [lb.name, Gitlab::Database::LoadBalancing::Session.new]
          end
        end

        def lookup(db)
          @session_map[db]
        end

        def use_primary!
          @session_map.values(&:use_primary!)
        end

        def ignore_writes(&)
          nest_sessions(@session_map.values, :without_sticky_writes, &)
        end

        def use_primary(&)
          nest_sessions(@session_map.values, :use_primary, &)
        end

        def use_replicas_for_read_queries(&)
          nest_sessions(@session_map.values, :use_replicas_for_read_queries, &)
        end

        def nest_sessions(sessions, method, &block)
          if sessions.empty?
            yield if block
          else
            session = sessions.shift
            session.public_send(method) do # rubocop: disable GitlabSecurity/PublicSend -- methods are verified
              nest_sessions(sessions, method, &block)
            end
          end
        end
      end
    end
  end
end
