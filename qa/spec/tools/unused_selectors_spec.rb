# frozen_string_literal: true

require 'spec_helper'

RSpec.describe QA::Tools::UnusedSelectors do
  describe '.find_selectors' do
    let(:progress_bar_instance) { instance_double(ProgressBar::Base) }
    let(:pathname_instance) { instance_double(Pathname) }
    let(:codebase_path) { 'path/to/codebase' }

    before do
      allow(progress_bar_instance).to receive(:progress=)
      allow(File).to receive(:expand_path).and_return(codebase_path)
      allow(File).to receive(:dirname).and_return('/path/to/todo')
      allow(File).to receive(:exist?).and_return(false)
      allow(Pathname).to receive(:new).and_return(pathname_instance)
      allow(pathname_instance).to receive(:relative_path_from).and_return(codebase_path)
    end

    context 'when not writing' do
      it 'finds selectors in Vue and Haml files and reads todo file' do
        expect(File).to receive(:join).with('/path/to/todo', 'unused_selector_todo.txt')

        allow(Dir).to receive(:glob).and_return(%W[#{codebase_path}/file1.vue #{codebase_path}/file2.haml])
        allow(File).to receive(:read).and_return("data-testid=\"selector1\"\ntestid: 'selector2'")
        allow(File).to receive(:join).with("path", "to", "codebase", "file1.vue")

        selectors = described_class.find_selectors([codebase_path], progress_bar_instance, false)

        expect(selectors).to eq('selector1' => [codebase_path, codebase_path],
          'selector2' => [codebase_path, codebase_path])
      end
    end

    context 'when writing' do
      it 'finds selectors in Vue and Haml files and does not read todo file' do
        codebase_path = 'path/to/codebase'
        expect(File).not_to receive(:join).with('/path/to/todo', 'unused_selector_todo.txt')

        allow(Dir).to receive(:glob).and_return(%W[#{codebase_path}/file1.vue #{codebase_path}/file2.haml])
        allow(File).to receive(:read).and_return("data-testid=\"selector1\"\ntestid: 'selector2'")
        allow(File).to receive(:join).with("path", "to", "codebase", "file1.vue")

        selectors = described_class.find_selectors([codebase_path], progress_bar_instance, true)

        expect(selectors).to eq('selector1' => [codebase_path, codebase_path],
          'selector2' => [codebase_path, codebase_path])
      end
    end
  end

  describe '.extract_selectors_from_files' do
    it 'extracts selectors from Vue and Haml files' do
      files = %w[/foo/bar/one/file1.vue /foo/bar/one/file2.haml]
      allow(File).to receive(:read).and_return("data-testid=\"selector1\"\ntestid: 'selector2'")
      allow(File).to receive(:expand_path).and_return('/foo/bar/one')

      selectors = described_class.extract_selectors_from_files(files, {})

      expect(selectors).to eq('selector1' => %w[file1.vue file2.haml], 'selector2' => %w[file1.vue file2.haml])
    end
  end

  describe '.find_unused_selectors' do
    let(:progress_bar_instance) { instance_double(ProgressBar::Base) }
    let(:progress_bar) { class_double(ProgressBar).as_stubbed_const }

    it 'finds unused selectors' do
      selectors = { 'selector1' => ['file1.vue'], 'selector2' => ['file2.haml'] }
      qa_directory_path = 'path/to/qa'
      specs_paths = ['path/to/specs']
      expect(progress_bar_instance).to receive(:progress=).exactly(3).times
      allow(Dir).to receive(:glob).and_return(%w[qa_file.rb spec_file.rb])
      allow(File).to receive(:read).with('qa_file.rb').and_return("element 'selector1'")
      allow(File).to receive(:read).with('spec_file.rb').and_return('selector2')

      unused_selectors = described_class.find_unused_selectors(selectors, qa_directory_path, specs_paths,
        progress_bar_instance)

      expect(unused_selectors).to eq({})
    end
  end

  describe '.output_unused_selectors' do
    it 'outputs unused selectors to the console' do
      selectors = { 'selector1' => ['file1.vue'], 'selector2' => ['file2.haml'] }

      expected_output = <<~OUTPUT
        ----------------------------------------------------------------
        Found unused selector - selector1
        found in file(s) - file1.vue
        ----------------------------------------------------------------
        Found unused selector - selector2
        found in file(s) - file2.haml
      OUTPUT

      expect { described_class.output_unused_selectors(selectors) }.to output(expected_output).to_stdout
    end
  end

  describe '.read_todo_file' do
    it 'reads selectors from the todo file' do
      todo_file_path = 'path/to/todo_file.txt'
      allow(File).to receive(:exist?).and_return(true)
      allow(File).to receive(:foreach).and_yield("selector1,file1.vue,file2.haml\n")

      todo_selectors = described_class.read_todo_file(todo_file_path)

      expect(todo_selectors).to eq('selector1' => %w[file1.vue file2.haml])
    end
  end
end
