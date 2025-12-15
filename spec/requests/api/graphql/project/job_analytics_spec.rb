# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Query.project.jobAnalytics', :click_house, :freeze_time, feature_category: :fleet_visibility do
  include GraphqlHelpers

  include_context 'with CI job analytics test data', with_pipelines: true

  let_it_be_with_reload(:user) { create(:user) }
  let(:current_user) { user }

  let(:job_analytics_args) { {} }

  let(:basic_fields) do
    {
      nodes: {
        name: nil,
        statistics: {
          duration_statistics: {
            p95: nil
          },
          success_rate: [:rate, { status: :SUCCESS }],
          failed_rate: [:rate, { status: :FAILED }],
          other_rate: [:rate, { status: :OTHER }]
        }
      }
    }
  end

  let(:simple_name_fields) do
    {
      nodes: {
        name: nil
      }
    }
  end

  let(:duration_stats_fields) do
    {
      nodes: {
        name: nil,
        statistics: {
          duration_statistics: {
            mean: nil
          }
        }
      }
    }
  end

  let(:pagination_fields) do
    {
      nodes: {
        name: nil,
        statistics: {
          duration_statistics: {
            mean: nil
          }
        }
      },
      page_info: {
        has_next_page: nil,
        has_previous_page: nil,
        start_cursor: nil,
        end_cursor: nil
      }
    }
  end

  let(:job_analytics_fields) { hash_to_graphql_fields(basic_fields) }

  let(:query) do
    graphql_query_for(
      :project,
      { fullPath: project.full_path },
      query_graphql_field(:jobAnalytics, job_analytics_args, job_analytics_fields)
    )
  end

  let(:nodes) { job_analytics_response['nodes'] }

  before do
    stub_application_setting(use_clickhouse_for_analytics: true)
  end

  def job_analytics_response
    graphql_data_at(:project, :job_analytics)
  end

  def expect_valid_job_analytics_response
    expect_graphql_errors_to_be_empty
    expect(job_analytics_response).not_to be_nil
    expect(nodes).to be_an(Array)
  end

  context 'when user does not have access' do
    let(:current_user) { create(:user) }

    it 'returns null' do
      post_graphql(query, current_user: current_user)

      expect(job_analytics_response).to be_nil
    end
  end

  context 'when user has read_build permission' do
    before do
      project.add_maintainer(user)
    end

    context 'with basic query' do
      it 'returns job analytics data' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
      end

      it 'returns aggregated metrics in nested structures' do
        post_graphql(query, current_user: current_user)
        expect_valid_job_analytics_response

        expect(nodes).to all(have_key('name'))
        expect(nodes).to all(have_key('statistics'))
      end
    end

    context 'with name search filter' do
      let(:job_analytics_args) { { nameSearch: 'compile' } }
      let(:job_analytics_fields) { hash_to_graphql_fields(duration_stats_fields) }

      it 'filters jobs by name' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.pluck('name')).to contain_exactly('compile', 'compile-slow')
      end
    end

    context 'with time range filters' do
      let(:job_analytics_args) { { fromTime: 13.hours.ago.iso8601, toTime: Time.current.iso8601 } }
      let(:job_analytics_fields) { hash_to_graphql_fields(duration_stats_fields) }

      it 'filters by time range' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.pluck('name')).to contain_exactly('compile', 'compile-slow', 'rspec',
          'lint', 'ref-build', 'source-build')
      end
    end

    context 'with source filter' do
      let(:job_analytics_args) { { source: :WEB } }
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              success_rate: [:rate, { status: :SUCCESS }]
            }
          }
        })
      end

      it 'filters by pipeline source' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.pluck('name')).to contain_exactly('source-build')
      end

      context 'with invalid source value' do
        let(:job_analytics_args) { { source: :INVALID_SOURCE } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        it 'returns a GraphQL error' do
          post_graphql(query, current_user: current_user)

          expect(graphql_errors).not_to be_empty
          expect_graphql_errors_to_include("Argument 'source' on Field 'jobAnalytics' has an invalid value")
        end
      end
    end

    context 'with ref filter' do
      let(:job_analytics_args) { { ref: 'feature-branch' } }
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              success_rate: [:rate, { status: :SUCCESS }]
            }
          }
        })
      end

      it 'filters by ref' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.pluck('name')).to contain_exactly('ref-build')
      end

      context 'with non existing ref value' do
        let(:job_analytics_args) { { ref: non_existing_project_hashed_path } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        it 'filters by ref' do
          post_graphql(query, current_user: current_user)

          expect_valid_job_analytics_response
          expect(nodes).to be_empty
        end
      end
    end

    context 'with sorting' do
      context 'when sorted by mean duration ascending' do
        let(:job_analytics_args) { { sort: :MEAN_DURATION_ASC } }
        let(:job_analytics_fields) { hash_to_graphql_fields(duration_stats_fields) }

        it 'sorts results by mean duration' do
          post_graphql(query, current_user: current_user)

          expect_valid_job_analytics_response
          durations = nodes.map { |n| n.dig('statistics', 'durationStatistics', 'mean') }
          expect(durations).to eq(durations.compact.sort)
        end
      end

      context 'when sorted by failure rate descending' do
        let(:job_analytics_args) { { sort: :FAILED_RATE_DESC } }
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              name: nil,
              statistics: {
                failed_rate: [:rate, { status: :FAILED }]
              }
            }
          })
        end

        it 'sorts results by failure rate' do
          post_graphql(query, current_user: current_user)

          expect_valid_job_analytics_response
          rates = nodes.map { |n| n.dig('statistics', 'failedRate') }
          expect(rates).to eq(rates.compact.sort.reverse)
        end
      end
    end

    context 'with all aggregations' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              duration_statistics: {
                mean: nil,
                p95: nil
              },
              success_rate: [:rate, { status: :SUCCESS }],
              failed_rate: [:rate, { status: :FAILED }],
              other_rate: [:rate, { status: :OTHER }]
            }
          }
        })
      end

      it 'returns all aggregation metrics' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response

        nodes.each do |node|
          statistics = node['statistics']
          expect(statistics['durationStatistics']).to have_key('mean')
          expect(statistics['durationStatistics']).to have_key('p95')
          expect(statistics).to have_key('successRate')
          expect(statistics).to have_key('failedRate')
          expect(statistics).to have_key('otherRate')
        end
      end
    end

    context 'with pagination' do
      let(:job_analytics_args) { { first: 2 } }
      let(:job_analytics_fields) { hash_to_graphql_fields(pagination_fields) }

      it 'supports pagination' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(job_analytics_response).to have_key('pageInfo')
        expect(job_analytics_response['nodes'].size).to eq(2)
      end

      context 'with cursor-based pagination' do
        it 'supports cursor-based pagination' do
          first_page_query = graphql_query_for(
            :project,
            { fullPath: project.full_path },
            query_graphql_field(
              :jobAnalytics,
              { first: 1, sort: :NAME_ASC },
              hash_to_graphql_fields({
                nodes: {
                  name: nil,
                  statistics: {
                    duration_statistics: {
                      mean: nil
                    }
                  }
                },
                page_info: {
                  has_next_page: nil,
                  end_cursor: nil
                }
              })
            )
          )

          post_graphql(first_page_query, current_user: current_user)

          expect(nodes.pluck('name')).to eq(%w[compile])

          page_info = job_analytics_response['pageInfo']
          cursor = page_info['endCursor']

          next_page_query = graphql_query_for(
            :project,
            { fullPath: project.full_path },
            query_graphql_field(:jobAnalytics, { first: 1, sort: :NAME_ASC, after: cursor },
              hash_to_graphql_fields(simple_name_fields))
          )

          post_graphql(next_page_query, current_user: current_user)
          expect_graphql_errors_to_be_empty
          expect(job_analytics_response['nodes'].pluck('name')).to eq(%w[compile-slow])
        end
      end

      context 'for backward pagination' do
        let(:job_analytics_args) { { last: 1, sort: :NAME_ASC } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        it 'returns last page of results' do
          post_graphql(query, current_user: current_user)

          expect_valid_job_analytics_response
          expect(nodes.pluck('name')).to contain_exactly('source-build')
        end

        context 'with cursor-based backward pagination' do
          it 'paginates backward' do
            last_page_query = graphql_query_for(
              :project,
              { fullPath: project.full_path },
              query_graphql_field(
                :jobAnalytics,
                { last: 1, sort: :NAME_ASC },
                hash_to_graphql_fields({
                  nodes: {
                    name: nil
                  },
                  page_info: {
                    end_cursor: nil
                  }
                })
              )
            )

            post_graphql(last_page_query, current_user: current_user)
            last_page_cursor = job_analytics_response['pageInfo']['endCursor']

            second_last_page_query = graphql_query_for(
              :project,
              { fullPath: project.full_path },
              query_graphql_field(
                :jobAnalytics,
                { last: 1, sort: :NAME_ASC, before: last_page_cursor },
                hash_to_graphql_fields({
                  nodes: {
                    name: nil
                  }
                })
              )
            )

            post_graphql(second_last_page_query, current_user: current_user)

            expect_valid_job_analytics_response
            expect(nodes.pluck('name')).to contain_exactly('rspec')
          end
        end
      end

      context 'with huge first limit value' do
        let(:job_analytics_args) { { first: 1000, sort: :NAME_ASC } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        before do
          allow_next_instance_of(Gitlab::Graphql::Pagination::ClickHouseAggregatedConnection) do |instance|
            allow(instance).to receive(:limit_value).and_return(5)
          end
        end

        it 'returns only 5 nodes' do
          post_graphql(query, current_user: current_user)

          expect_valid_job_analytics_response
          expect(nodes.count).to eq(5)
        end
      end
    end

    context 'with complex filters' do
      let(:job_analytics_args) do
        {
          nameSearch: 'source',
          source: :WEB,
          ref: 'master',
          fromTime: 7.days.ago.iso8601,
          toTime: Time.current.iso8601,
          sort: :FAILED_RATE_ASC
        }
      end

      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            stage: {
              name: nil
            },
            statistics: {
              duration_statistics: {
                mean: nil
              },
              failed_rate: [:rate, { status: :FAILED }]
            }
          }
        })
      end

      it 'applies multiple filters correctly' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.pluck('name')).to contain_exactly('source-build')
      end
    end

    context 'when ClickHouse is not configured' do
      before do
        allow(::Gitlab::ClickHouse).to receive(:configured?).and_return(false)
      end

      it 'returns resource not found error' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_include("The resource that you are attempting to access does not exist or you don't " \
          "have permission to perform this action")
      end
    end

    context 'with invalid sort value' do
      let(:job_analytics_args) { { sort: 'INVALID_SORT' } }
      let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

      it 'returns a GraphQL error' do
        post_graphql(query, current_user: current_user)

        expect(graphql_errors).not_to be_empty
        expect_graphql_errors_to_include("Argument 'sort' on Field 'jobAnalytics' has an invalid value")
      end
    end

    context 'with stage selection' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            stage: {
              id: nil,
              name: nil
            },
            statistics: {
              total_count: [:count]
            }
          }
        })
      end

      it 'returns stage information' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes).to all(have_key('stage'))
      end
    end

    context 'when only name is requested' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil
          }
        })
      end

      it 'works with minimal field selection' do
        post_graphql(query, current_user: current_user)

        expect_valid_job_analytics_response
        expect(nodes.first.keys).to eq(['name'])
      end
    end

    describe 'count fields with status parameter' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              success_count: [:count, { status: :SUCCESS }],
              failed_count: [:count, { status: :FAILED }],
              total_count: [:count]
            }
          }
        })
      end

      it 'returns count fields for each job' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty
        expect(nodes).to be_an(Array)
        expect(nodes).to all(have_key('statistics'))

        nodes.each do |node|
          statistics = node['statistics']
          expect(statistics).to have_key('successCount')
          expect(statistics).to have_key('failedCount')
          expect(statistics).to have_key('totalCount')
        end
      end

      it 'returns correct count values' do
        post_graphql(query, current_user: current_user)

        compile_node = nodes.find { |n| n['name'] == 'compile' }
        rspec_node = nodes.find { |n| n['name'] == 'rspec' }

        # compile: 3 successful builds
        expect(compile_node['statistics']['successCount'].to_i).to eq(3)
        expect(compile_node['statistics']['failedCount'].to_i).to eq(0)
        expect(compile_node['statistics']['totalCount'].to_i).to eq(3)

        # rspec: 2 failed, 1 canceled (other)
        expect(rspec_node['statistics']['successCount'].to_i).to eq(0)
        expect(rspec_node['statistics']['failedCount'].to_i).to eq(2)
        expect(rspec_node['statistics']['totalCount'].to_i).to eq(3)
      end
    end

    describe 'combining counts with rates using status parameter' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              success_count: [:count, { status: :SUCCESS }],
              failed_count: [:count, { status: :FAILED }],
              success_rate: [:rate, { status: :SUCCESS }],
              failed_rate: [:rate, { status: :FAILED }],
              total_count: [:count]
            }
          }
        })
      end

      it 'returns both counts and rates' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty

        compile_node = nodes.find { |n| n['name'] == 'compile' }
        statistics = compile_node['statistics']

        # Verify counts
        expect(statistics['successCount'].to_i).to eq(3)
        expect(statistics['failedCount'].to_i).to eq(0)
        expect(statistics['totalCount'].to_i).to eq(3)

        # Verify rates
        expect(statistics['successRate']).to eq(100.0)
        expect(statistics['failedRate']).to eq(0.0)
      end

      it 'allows frontend to calculate custom rates from counts' do
        post_graphql(query, current_user: current_user)

        rspec_node = nodes.find { |n| n['name'] == 'rspec' }
        statistics = rspec_node['statistics']

        calculated_failed_rate = ((statistics['failedCount'].to_f / Float(statistics['totalCount'])) * 100).round(2)
        expect(calculated_failed_rate).to be_within(0.01).of(statistics['failedRate'])
      end
    end

    describe 'durationStatistics field' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              duration_statistics: {
                mean: nil,
                p50: nil,
                p95: nil
              }
            }
          }
        })
      end

      it 'returns duration statistics as a nested object' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty
        expect(nodes).to be_an(Array)
        expect(nodes).to all(have_key('statistics'))

        nodes.each do |node|
          stats = node['statistics']['durationStatistics']
          expect(stats).to have_key('mean')
          expect(stats).to have_key('p50')
          expect(stats).to have_key('p95')
        end
      end

      it 'returns correct duration values' do
        post_graphql(query, current_user: current_user)

        compile_node = nodes.find { |n| n['name'] == 'compile' }
        stats = compile_node['statistics']['durationStatistics']

        # compile jobs have 1 second duration
        expect(stats['mean']).to eq(1.0)
        expect(stats['p50']).to eq(1.0)
        expect(stats['p95']).to eq(1.0)
      end
    end

    describe 'p50 duration field' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              duration_statistics: {
                p50: nil
              }
            }
          }
        })
      end

      it 'returns p50 (median) duration' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty
        nodes.each do |node|
          expect(node['statistics']['durationStatistics']).to have_key('p50')
        end
      end
    end

    describe 'sorting by p50 duration' do
      let(:job_analytics_args) { { sort: :P50_DURATION_ASC } }
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              duration_statistics: {
                p50: nil
              }
            }
          }
        })
      end

      it 'sorts by p50 duration ascending' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty
        durations = nodes.map { |n| n.dig('statistics', 'durationStatistics', 'p50') }
        expect(durations).to eq(durations.compact.sort)
      end
    end

    describe 'all percentile values' do
      let(:job_analytics_fields) do
        hash_to_graphql_fields({
          nodes: {
            name: nil,
            statistics: {
              duration_statistics: {
                p50: nil,
                p75: nil,
                p90: nil,
                p95: nil,
                p99: nil
              }
            }
          }
        })
      end

      it 'returns all percentile values' do
        post_graphql(query, current_user: current_user)

        expect_graphql_errors_to_be_empty
        nodes.each do |node|
          stats = node['statistics']['durationStatistics']
          expect(stats).to have_key('p50')
          expect(stats).to have_key('p75')
          expect(stats).to have_key('p90')
          expect(stats).to have_key('p95')
          expect(stats).to have_key('p99')
        end
      end
    end

    describe 'sorting by different percentiles' do
      context 'when sorted by p75 duration' do
        let(:job_analytics_args) { { sort: :P75_DURATION_DESC } }
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              name: nil,
              statistics: {
                duration_statistics: {
                  p75: nil
                }
              }
            }
          })
        end

        it 'sorts by p75 duration descending' do
          post_graphql(query, current_user: current_user)

          expect_graphql_errors_to_be_empty
          durations = nodes.map { |n| n.dig('statistics', 'durationStatistics', 'p75') }
          expect(durations).to eq(durations.compact.sort.reverse)
        end
      end

      context 'when sorted by p99 duration' do
        let(:job_analytics_args) { { sort: :P99_DURATION_ASC } }
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              name: nil,
              statistics: {
                duration_statistics: {
                  p99: nil
                }
              }
            }
          })
        end

        it 'sorts by p99 duration ascending' do
          post_graphql(query, current_user: current_user)

          expect_graphql_errors_to_be_empty
          durations = nodes.map { |n| n.dig('statistics', 'durationStatistics', 'p99') }
          expect(durations).to eq(durations.compact.sort)
        end
      end
    end

    describe 'when no duration aggregations are requested' do
      it 'does not include durationStatistics when only status stats are requested' do
        query_without_duration = graphql_query_for(
          :project,
          { fullPath: project.full_path },
          query_graphql_field(
            :jobAnalytics,
            {},
            hash_to_graphql_fields({
              nodes: {
                name: nil,
                statistics: {
                  total_count: [:count]
                }
              }
            })
          )
        )

        post_graphql(query_without_duration, current_user: current_user)

        expect_graphql_errors_to_be_empty
        expect(nodes).to all(have_key('statistics'))
        nodes.each do |node|
          expect(node['statistics'].keys).not_to include('durationStatistics')
        end
      end
    end

    describe 'edge cases for field selection and aggregation detection' do
      before do
        post_graphql(query, current_user: current_user)
      end

      context 'when selecting no fields' do
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              statistics: {
                duration_statistics: {
                  mean: nil
                }
              }
            }
          })
        end

        it 'uses name field internally for grouping even when not requested' do
          expect_valid_job_analytics_response
          expect(nodes).to all(have_key('statistics'))
          expect(nodes.size).to be > 0
          expect(nodes.first['statistics']['durationStatistics']).to have_key('mean')
        end
      end

      context 'when requesting rate without status argument' do
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              name: nil,
              statistics: {
                overall_rate: [:rate]
              }
            }
          })
        end

        it 'returns rate for all statuses combined' do
          expect_valid_job_analytics_response
          expect(nodes).to all(have_key('statistics'))

          # Rate without status should return overall success rate
          nodes.each do |node|
            expect(node['statistics']).to have_key('overallRate')
            expect(node['statistics']['overallRate']).to be_a(Numeric)
          end
        end
      end

      context 'when no statistics field is selected' do
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            nodes: {
              name: nil
            }
          })
        end

        it 'returns only name without statistics' do
          expect_valid_job_analytics_response
          expect(nodes).to all(have_key('name'))
          expect(nodes.first.keys).to eq(['name'])
        end
      end

      context 'when using edges instead of nodes' do
        let(:job_analytics_fields) do
          hash_to_graphql_fields({
            edges: {
              node: {
                name: nil,
                statistics: {
                  duration_statistics: {
                    mean: nil
                  }
                }
              }
            }
          })
        end

        it 'works with edges structure' do
          expect_graphql_errors_to_be_empty
          edges = job_analytics_response['edges']
          expect(edges).to be_an(Array)
          expect(edges).not_to be_empty
          expect(edges.first).to have_key('node')
          expect(edges.first['node']).to have_key('name')
          expect(edges.first['node']).to have_key('statistics')
        end
      end

      context 'when sorting by name' do
        let(:job_analytics_args) { { sort: :NAME_ASC } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        it 'sorts by name without requiring aggregations' do
          expect_valid_job_analytics_response
          names = nodes.pluck('name')
          expect(names).to eq(names.sort)
        end
      end

      context 'when sorting by name descending' do
        let(:job_analytics_args) { { sort: :NAME_DESC } }
        let(:job_analytics_fields) { hash_to_graphql_fields(simple_name_fields) }

        it 'sorts by name in descending order' do
          expect_valid_job_analytics_response
          names = nodes.pluck('name')
          expect(names).to eq(names.sort.reverse)
        end
      end
    end
  end

  context 'when project is private' do
    let_it_be_with_reload(:private_project) { create(:project, :private) }
    let(:project) { private_project }

    let(:job_analytics_fields) do
      hash_to_graphql_fields({
        nodes: {
          name: nil,
          statistics: {
            duration_statistics: {
              mean: nil
            }
          }
        }
      })
    end

    context 'when user is not a member' do
      it 'returns null for the entire project' do
        post_graphql(query, current_user: user)

        expect(graphql_data_at(:project)).to be_nil
      end
    end

    context 'when user is a member' do
      before_all do
        private_project.add_maintainer(user)
      end

      it 'returns job analytics data' do
        post_graphql(query, current_user: user)

        expect_graphql_errors_to_be_empty
        expect(graphql_data_at(:project)).not_to be_nil
      end
    end
  end

  context 'with public project and anonymous user' do
    let(:current_user) { nil }

    it 'does not return job analytics data' do
      post_graphql(query, current_user: current_user)

      expect_graphql_errors_to_be_empty
      expect(graphql_data_at(:project)).to be_nil
    end
  end
end
