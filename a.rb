parsed = Gitlab::Database::QueryAnalyzer.instance.send(:parse, File.read('a.sql'), ApplicationRecord.connection, 'load')
Gitlab::Database::QueryAnalyzers::Cells::ShardingAnalyzer.analyze(parsed)

parsed = Gitlab::Database::QueryAnalyzer.instance.send(:parse, File.read('a_with_organization_id.sql'), ApplicationRecord.connection, 'load')
Gitlab::Database::QueryAnalyzers::Cells::ShardingAnalyzer.analyze(parsed)
