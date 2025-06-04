# frozen_string_literal: true

class PersonalAccessTokensFinder
  # Groups that experience database timeouts have a minimum of 1000 billable seats
  # See https://log.gprd.gitlab.net/app/r/s/Fu0tm
  MIN_NUMBER_OF_USERS_BEFORE_OPTIMIZATION = -1 # 800

  # Based on PersonalAccessToken.simple_sorts
  # Static hash sorting hashes are needed since the exisiting lambdas
  # can't be used for sorting in the optimization
  SORT_ORDER_KEYS_FOR_GROUP_CREDENTIALS_INVENTORY = {
    # Expiried_at
    'expires_asc' => { expires_at: :asc, id: :desc },
    'expires_at_asc_id_desc' => { expires_at: :asc, id: :desc },
    'expires_desc' => { expires_at: :desc, id: :desc },

    # Last_used
    'last_used_asc' => { last_used_at: :asc, id: :desc },
    'last_used_desc' => { last_used_at: :desc, id: :desc },

    # Created_at
    'created_asc' => { created_at: :asc, id: :desc },
    'created_at_asc' => { created_at: :asc, id: :desc },
    'created_date' => { created_at: :desc, id: :asc },
    'created_desc' => { created_at: :desc, id: :asc },
    'created_at_desc' => { created_at: :desc, id: :asc },

    # IDs
    'id_asc' => { id: :asc },
    'id_desc' => { id: :desc },

    # Name
    'name_asc' => { name: :asc, id: :desc },
    'name_desc' => { name: :desc, id: :asc },

    # Updated_at
    'updated_asc' => { updated_at: :asc, id: :desc },
    'updated_at_asc' => { updated_at: :asc, id: :desc },
    'updated_desc' => { updated_at: :desc, id: :asc },
    'updated_at_desc' => { updated_at: :desc, id: :asc }
  }.freeze

  attr_accessor :params

  delegate :build, :find, :find_by_id, :find_by_token, to: :execute

  def initialize(params = {}, current_user = nil)
    @params = params
    @current_user = current_user
  end

  def execute
    if use_group_credentials_inventory_pat_finder?
      optimized_execute_for_group_credentials_inventory
    else
      tokens = PersonalAccessToken.all
      tokens = by_current_user(tokens)
      tokens = by_user(tokens)
      tokens = by_users(tokens)
      tokens = by_impersonation(tokens)
      tokens = by_state(tokens)
      tokens = by_owner_type(tokens)
      tokens = by_revoked_state(tokens)
      tokens = by_created_before(tokens)
      tokens = by_created_after(tokens)
      tokens = by_expires_before(tokens)
      tokens = by_expires_after(tokens)
      tokens = by_last_used_before(tokens)
      tokens = by_last_used_after(tokens)
      tokens = by_search(tokens)
      tokens = by_organization(tokens)
      tokens = tokens.allow_cross_joins_across_databases(url: "https://gitlab.com/gitlab-org/gitlab/-/issues/436657")
      sort(tokens)
    end
  end

  # Executes an optimized query for retrieving personal access tokens in the group credentials inventory.
  # This method is specifically designed for performance when displaying tokens in the credentials inventory
  # for a group by using recursive queries and composite indexes for sorting
  #
  # @return [ActiveRecord::Relation] a relation of personal access tokens
  # @note Requires a limit to be applied after execution. Gitlab's current Kaminari default is 20.
  # @reference See https://docs.gitlab.com/development/database/efficient_in_operator_queries
  def optimized_execute_for_group_credentials_inventory
    # rubocop:disable CodeReuse/ActiveRecord -- where clauses needed for AREL optimization
    pat_table = PersonalAccessToken.arel_table
    base_scope = PersonalAccessToken.where(impersonation: false) # False impersonation need to match array_mapping_scope

    scope = filtered_pats_for_group_credentials_inventory_finder(base_scope)
              .order(sort_order_for_group_credentials_inventory_finder)

    array_scope = enterprise_users.select(:id)

    array_mapping_scope = ->(id_expression) {
      base_mapping_scope_query = PersonalAccessToken
        .where(pat_table[:user_id].eq(id_expression))
        .where(pat_table[:impersonation].eq(false)) # Needed for each composite index

      filtered_pats_for_group_credentials_inventory_finder(base_mapping_scope_query)
    }

    # See https://docs.gitlab.com/development/database/pagination_performance_guidelines/#tie-breaker-column
    finder_query = if sort_order == 'id_asc' || sort_order == 'id_desc'
                     ->(id_expression) {
                       PersonalAccessToken.where(pat_table[:id].eq(id_expression))
                     }
                   else
                     ->(_created_at_expression, id_expression) {
                       PersonalAccessToken.where(pat_table[:id].eq(id_expression))
                     }
                   end

    # rubocop:enable CodeReuse/ActiveRecord
    Gitlab::Pagination::Keyset::InOperatorOptimization::QueryBuilder.new(
      scope: scope,
      array_scope: array_scope,
      array_mapping_scope: array_mapping_scope,
      finder_query: finder_query
    ).execute
  end

  private

  attr_reader :current_user

  def by_current_user(tokens)
    return tokens if current_user.nil? || current_user.can_admin_all_resources?

    unless Ability.allowed?(current_user, :read_user_personal_access_tokens, params[:user])
      return PersonalAccessToken.none
    end

    tokens
  end

  def by_owner_type(tokens)
    case @params[:owner_type]
    when 'human'
      tokens.owner_is_human
    else
      tokens
    end
  end

  def by_user(tokens)
    return tokens unless @params[:user]

    tokens.for_user(@params[:user])
  end

  def by_users(tokens)
    return tokens unless @params[:users]

    tokens.for_users(@params[:users])
  end

  def sort(tokens)
    available_sort_orders = PersonalAccessToken.simple_sorts.keys

    return tokens unless available_sort_orders.include?(params[:sort])

    tokens.order_by(params[:sort])
  end

  def by_impersonation(tokens)
    case @params[:impersonation]
    when true
      tokens.with_impersonation
    when false
      tokens.without_impersonation
    else
      tokens
    end
  end

  def by_state(tokens)
    case @params[:state]
    when 'active'
      tokens.active
    when 'inactive'
      tokens.inactive
    else
      tokens
    end
  end

  def by_revoked_state(tokens)
    return tokens unless params.has_key?(:revoked)

    params[:revoked] ? tokens.revoked : tokens.not_revoked
  end

  def by_created_before(tokens)
    return tokens unless params[:created_before]

    tokens.created_before(params[:created_before])
  end

  def by_created_after(tokens)
    return tokens unless params[:created_after]

    tokens.created_after(params[:created_after])
  end

  def by_expires_before(tokens)
    return tokens unless params[:expires_before]

    tokens.expires_before(params[:expires_before])
  end

  def by_expires_after(tokens)
    return tokens unless params[:expires_after]

    tokens.expires_after(params[:expires_after])
  end

  def by_last_used_before(tokens)
    return tokens unless params[:last_used_before]

    tokens.last_used_before(params[:last_used_before])
  end

  def by_last_used_after(tokens)
    return tokens unless params[:last_used_after]

    tokens.last_used_after(params[:last_used_after])
  end

  def by_search(tokens)
    return tokens unless params[:search]

    tokens.search(params[:search])
  end

  def by_organization(tokens)
    return tokens unless params[:organization]

    tokens.for_organization(params[:organization])
  end

  def enterprise_users
    # This params is only ever passed to this finder
    # from the Group_Credentials_Inventory controller as enterprise_users
    params[:users]
  end

  def sort_order
    params[:sort]
  end

  def use_group_credentials_inventory_pat_finder?
    return false unless enterprise_users.present?
    return false unless params[:impersonation] == false

    return false unless enterprise_users
        .limit(MIN_NUMBER_OF_USERS_BEFORE_OPTIMIZATION + 1).count > MIN_NUMBER_OF_USERS_BEFORE_OPTIMIZATION

    true
  end

  def sort_order_for_group_credentials_inventory_finder
    SORT_ORDER_KEYS_FOR_GROUP_CREDENTIALS_INVENTORY[sort_order] || { expires_at: :asc, id: :desc }
  end

  def filtered_pats_for_group_credentials_inventory_finder(base_query)
    tokens = by_state(base_query)
    tokens = by_revoked_state(tokens)

    tokens = by_created_before(tokens)
    tokens = by_created_after(tokens)
    tokens = by_expires_before(tokens)
    tokens = by_expires_after(tokens)
    tokens = by_last_used_before(tokens)
    tokens = by_last_used_after(tokens)

    by_search(tokens)
  end
end
