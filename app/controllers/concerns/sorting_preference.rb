# frozen_string_literal: true

module SortingPreference
  def set_sort_order
    set_sort_order_from_user_preference || set_sort_order_from_cookie || default_sort_order
  end

  # Implement sorting_field method on controllers
  # to choose which column to store the sorting parameter.
  def sorting_field
    nil
  end

  # Implement default_sort_order method on controllers
  # to choose which default sort should be applied if
  # sort param is not provided.
  def default_sort_order
    nil
  end

  # Implement legacy_sort_cookie_name method on controllers
  # to set sort from cookie for backwards compatibility.
  def legacy_sort_cookie_name
    nil
  end

  private

  def set_sort_order_from_user_preference
    return unless current_user
    return unless sorting_field

    user_preference = current_user.user_preference

    sort_param = params[:sort]
    sort_param ||= user_preference[sorting_field]

    return sort_param if Gitlab::Database.read_only?

    if user_preference[sorting_field] != sort_param
      user_preference.update(sorting_field => sort_param)
    end

    sort_param
  end

  def set_sort_order_from_cookie
    return unless legacy_sort_cookie_name

    sort_param = params[:sort] if params[:sort].present?
    # fallback to legacy cookie value for backward compatibility
    sort_param ||= cookies[legacy_sort_cookie_name]
    sort_param ||= cookies[remember_sorting_key]

    sort_value = update_cookie_value(sort_param)
    set_secure_cookie(remember_sorting_key, sort_value)
    sort_value
  end

  # rubocop:disable Gitlab/ModuleWithInstanceVariables
  def remember_sorting_key
    collection_type = if sorting_field == MergeRequest::SORTING_PREFERENCE_FIELD
                        'MergeRequest'
                      elsif sorting_field == Issue::SORTING_PREFERENCE_FIELD
                        'Issue'
                      end

    @remember_sorting_key ||= "#{collection_type.try(:downcase)}_sort"
  end
  # rubocop:enable Gitlab/ModuleWithInstanceVariables

  # Update old values to the actual ones.
  def update_cookie_value(value)
    case value
    when 'id_asc'             then sort_value_oldest_created
    when 'id_desc'            then sort_value_recently_created
    when 'downvotes_asc'      then sort_value_popularity
    when 'downvotes_desc'     then sort_value_popularity
    else value
    end
  end
end
