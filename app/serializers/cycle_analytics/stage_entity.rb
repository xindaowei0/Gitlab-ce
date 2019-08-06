# frozen_string_literal: true

class CycleAnalytics::StageEntity < Grape::Entity
  expose :name
  expose :legend
  expose :description
  expose :id
  expose :relative_position, as: :position
  expose :hidden
  expose :custom
  expose :start_event_identifier
  expose :end_event_identifier

  def id
    object.id || object.name
  end

  def legend
    if object.matches_with_stage_params?(Gitlab::CycleAnalytics::DefaultStages.params_for_test_stage)
      _("Related Jobs")
    elsif object.matches_with_stage_params?(Gitlab::CycleAnalytics::DefaultStages.params_for_staging_stage)
      _("Related Deployed Jobs")
    elsif object.subject_model.eql?(Issue)
      _("Related Issues")
    elsif object.subject_model.eql?(MergeRequest)
      _("Related Merged Requests")
    end
  end

  def description
    ''
  end
end
