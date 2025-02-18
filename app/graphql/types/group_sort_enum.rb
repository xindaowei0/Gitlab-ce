# frozen_string_literal: true

module Types
  class GroupSortEnum < SortEnum
    graphql_name 'GroupSort'
    description 'Values for sorting groups'

    value 'ID_ASC', 'ID by ascending order.', value: :id_asc
    value 'ID_DESC', 'ID by descending order.', value: :id_desc
    value 'NAME_ASC', 'Name by ascending order.', value: :name_asc
    value 'NAME_DESC', 'Name by descending order.', value: :name_desc
    value 'PATH_ASC', 'Path by ascending order.', value: :path_asc
    value 'PATH_DESC', 'Path by descending order.', value: :path_desc
  end
end
