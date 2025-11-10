# frozen_string_literal: true

module API
  module Ci
    class RunnerAdmissionControllers < ::API::Base
      include ::API::PaginationParams

      feature_category :continuous_integration
      before do
        authenticated_as_admin!
      end

      resource :runner_admission_controllers do
        desc 'List runner admission controllers' do
          detail 'Get all runner admission controllers.'
          is_array true
          success Entities::Ci::RunnerAdmissionController
          tags %w[runner_admission_controllers]
          failure [
            { code: 403, message: 'Forbidden' }
          ]
        end
        params do
          use :pagination
        end
        get do
          controllers = ::Ci::RunnerAdmissionController.all

          present paginate(controllers), with: Entities::Ci::RunnerAdmissionController
        end

        desc 'Get single runner admission controller' do
          detail 'Get a runner admission controller by using the ID of the controller.'
          success Entities::Ci::RunnerAdmissionController
          failure [
            { code: 403, message: 'Forbidden' },
            { code: 404, message: 'Not found' }
          ]
          tags %w[runner_admission_controllers]
        end
        params do
          requires :id, type: Integer, desc: 'ID of the runner admission controller'
        end
        get ':id' do
          controller = ::Ci::RunnerAdmissionController.find_by_id(params[:id])

          if controller
            present controller, with: Entities::Ci::RunnerAdmissionController
          else
            not_found!
          end
        end

        desc 'Register a runner admission controller' do
          detail 'Register a new runner admission controller.'
          success Entities::Ci::RunnerAdmissionController
          failure [
            { code: 403, message: 'Forbidden' },
            { code: 400, message: 'Bad Request' }
          ]
          tags %w[runner_admission_controllers]
        end
        params do
          optional :description, type: String, desc: 'Description of the runner admission controller',
            documentation: { example: 'Controller for managing runner admissions' }
        end
        post do
          controller = ::Ci::RunnerAdmissionController.new(description: params[:description])

          if controller.save
            present controller, with: Entities::Ci::RunnerAdmissionController
          else
            bad_request!(controller.errors.full_messages.to_sentence)
          end
        end

        desc 'Delete a runner admission controller' do
          detail 'Delete a runner admission controller by using the ID of the controller.'
          success Entities::Ci::RunnerAdmissionController
          failure [
            { code: 403, message: 'Forbidden' },
            { code: 404, message: 'Not found' }
          ]
          tags %w[runner_admission_controllers]
        end
        params do
          requires :id, type: Integer, desc: 'ID of the runner admission controller'
        end
        delete ':id' do
          controller = ::Ci::RunnerAdmissionController.find_by_id(params[:id])

          if controller
            controller.destroy
            no_content!
          else
            not_found!
          end
        end
      end
    end
  end
end
