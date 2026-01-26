# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::GitalyClient::CircuitBreaker, :clean_gitlab_redis_rate_limiting, feature_category: :gitaly do
  subject(:circuit_breaker) { described_class.new(service: service, rpc: rpc) }

  let(:service) { :ref_service }
  let(:rpc) { :find_branch }
  let(:resource_exhausted_error) { GRPC::ResourceExhausted.new('Gitaly exhausted') }

  describe '#call' do
    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(add_circuit_breaker_to_gitaly: false)
      end

      it 'executes block without circuit breaker' do
        result = circuit_breaker.call { 'success' }

        expect(result).to eq('success')
      end

      it 'does not open circuit after multiple failures' do
        15.times do
          expect { circuit_breaker.call { raise resource_exhausted_error } }
            .to raise_error(GRPC::ResourceExhausted)
        end
      end
    end

    context 'when feature flag is enabled' do
      context 'when request is authenticated' do
        let(:user) { build(:user) }

        it 'bypasses circuit breaker and executes block' do
          Gitlab::ApplicationContext.with_context(user: user) do
            result = circuit_breaker.call { 'success' }

            expect(result).to eq('success')
          end
        end

        it 'does not open circuit after multiple failures' do
          Gitlab::ApplicationContext.with_context(user: user) do
            15.times do
              expect { circuit_breaker.call { raise resource_exhausted_error } }
                .to raise_error(GRPC::ResourceExhausted)
            end
          end
        end
      end

      context 'when request is unauthenticated' do
        it 'executes block successfully' do
          result = circuit_breaker.call { 'success' }

          expect(result).to eq('success')
        end

        it 'opens circuit after threshold of ResourceExhausted errors' do
          10.times do
            expect { circuit_breaker.call { raise resource_exhausted_error } }
              .to raise_error(GRPC::ResourceExhausted)
          end

          expect { circuit_breaker.call { 'should not execute' } }
            .to raise_error(Gitlab::Git::ResourceExhaustedError, /Circuit is open/)
        end

        it 'does not catch other exceptions' do
          15.times do
            expect { circuit_breaker.call { raise GRPC::Internal, 'internal error' } }
              .to raise_error(GRPC::Internal)
          end
        end

        it 'isolates circuits by service and rpc' do
          cb1 = described_class.new(service: :ref_service, rpc: :find_branch)
          cb2 = described_class.new(service: :ref_service, rpc: :find_tag)

          10.times do
            expect { cb1.call { raise resource_exhausted_error } }
              .to raise_error(GRPC::ResourceExhausted)
          end

          expect { cb1.call { 'test' } }
            .to raise_error(Gitlab::Git::ResourceExhaustedError, /Circuit is open/)

          expect { cb2.call { 'success' } }.not_to raise_error
        end
      end

      context 'when switching between authenticated and unauthenticated' do
        let(:user) { build(:user) }

        it 'respects authentication context' do
          # Open circuit with unauthenticated requests
          10.times do
            expect { circuit_breaker.call { raise resource_exhausted_error } }
              .to raise_error(GRPC::ResourceExhausted)
          end

          expect { circuit_breaker.call { 'test' } }
            .to raise_error(Gitlab::Git::ResourceExhaustedError, /Circuit is open/)

          # Authenticated request bypasses circuit
          Gitlab::ApplicationContext.with_context(user: user) do
            expect { circuit_breaker.call { raise resource_exhausted_error } }
              .to raise_error(GRPC::ResourceExhausted)
          end

          # Back to unauthenticated - circuit still open
          expect { circuit_breaker.call { 'test' } }
            .to raise_error(Gitlab::Git::ResourceExhaustedError, /Circuit is open/)
        end
      end
    end
  end
end
