# frozen_string_literal: true

ActiveSupport.on_load(:active_record) do
  # Prepend into AbstractAdapter doesn't fully work, so we prepend to
  # actual adapter we use.
  if Gitlab.config.cell.enabled
    ActiveRecord::ConnectionAdapters::PostgreSQLAdapter
      .prepend(Cells::TransactionCallback)
  end
end
