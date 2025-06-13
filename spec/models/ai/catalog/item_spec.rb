# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ai::Catalog::Item, feature_category: :ai_abstraction_layer do
  it 'does something' do
    agent = Ai::Catalog::Agent.create!(name: 'Agent', description: 'The best agent')

    expect(agent.name).to eq('Agent')
    expect(agent.description).to eq('The best agent')
    expect(agent.system).to be(false)
    expect(agent.item).to have_attributes(name: 'Agent', description: 'The best agent', type_id: 'agent', system: false)

    workflow = Ai::Catalog::Workflow.new(name: 'Workflow', description: 'The best workflow')
    workflow.save!

    expect(workflow.name).to eq('Workflow')
    expect(workflow.description).to eq('The best workflow')
    expect(workflow.system).to be(false)
    expect(workflow.item).to have_attributes(name: 'Workflow', description: 'The best workflow', type_id: 'workflow', system: false)

    tool = Ai::Catalog::Tool.new
    tool.name = 'Tool'
    tool.description = 'The best tool'
    tool.system = true
    tool.save!

    expect(tool.name).to eq('Tool')
    expect(tool.description).to eq('The best tool')
    expect(tool.system).to be(true)
    expect(tool.item).to have_attributes(name: 'Tool', description: 'The best tool', type_id: 'tool', system: true)

    agent.name = 'Updated Agent'
    agent.description = 'Even better agent'
    agent.system = true
    agent.save!
    agent.reload

    expect(agent.name).to eq('Updated Agent')
    expect(agent.description).to eq('Even better agent')
    expect(agent.system).to be(true)
    expect(agent.item).to have_attributes(name: 'Updated Agent', description: 'Even better agent', type_id: 'agent', system: true)
    workflow.update(name: 'Updated Workflow', description: 'Even better workflow', system: true)
    workflow.reload

    expect(workflow.name).to eq('Updated Workflow')
    expect(workflow.description).to eq('Even better workflow')
    expect(workflow.system).to be(true)
    expect(workflow.item).to have_attributes(name: 'Updated Workflow', description: 'Even better workflow', type_id: 'workflow', system: true)

    tool.item.name = 'Updated Tool'
    tool.item.description = 'Even better tool'
    tool.item.system = false
    tool.save!
    tool.reload

    expect(tool.name).to eq('Updated Tool')
    expect(tool.description).to eq('Even better tool')
    expect(tool.system).to be(false)
    expect(tool.item).to have_attributes(name: 'Updated Tool', description: 'Even better tool', type_id: 'tool', system: false)
  end
end
