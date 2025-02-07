module Gitlab
  module WorkItems
    module Views
      class ListGenerator
        def self.from_board(board)
          board.lists.map do |list|
            BoardListDefinition.new(list)
          end
        end
      end
    end
  end
end
