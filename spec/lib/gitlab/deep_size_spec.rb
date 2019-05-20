require 'spec_helper'

describe Gitlab::DeepSize do
  let (:data) do
    { 
      a: [1, 2, 3],
      b: { 
        c: [4, 5],
        d: [
          { e: [[6], [7]] }
        ],
      }
    }
  end
  let (:max_size) { 1.kilobyte }
  let (:max_depth) { 10 }
  let (:data_size) { described_class.new(data, max_size: max_size, max_depth: max_depth) }

  describe '#valid?' do
    context 'when data within size and depth limits' do
      it 'returns true' do
        expect(data_size.valid?).to be true
      end
    end

    context 'when data not within size limit' do
      let (:max_size) { 200.bytes }

      it 'returns false' do
        expect(data_size.valid?).to be false
      end
    end

    context 'when data not within depth limit' do
      let (:max_depth) { 2 }

      it 'returns false' do
        expect(data_size.valid?).to be false
      end
    end
  end
end
