# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::GitRefValidator, feature_category: :gitaly do
  using RSpec::Parameterized::TableSyntax

  describe '.valid_name?' do
    context 'with valid reference names' do
      where(:ref_name) do
        [
          # From libgit2 C tests (https://github.com/libgit2/libgit2/blob/v1.9.1/tests/libgit2/refs/isvalidname.c)
          ['refs/tags/0.17.0'],
          ['refs/LEVELS'],
          ['HEAD'],
          ['ONE_LEVEL'],
          ['refs/stash'],
          ['refs/remotes/origin/bim_with_3d@11296'],
          ['refs/master{yesterday'],
          ['refs/master}yesterday'],
          ['refs/master{yesterday}'],
          # Additional valid cases
          ['refs/heads/feature/new'],
          ['refs/heads/implement_@all'],
          ['refs/heads/my_new_feature'],
          ['refs/heads/my-branch'],
          ['refs/heads/#1'],
          ['feature/refs/heads/foo'],
          ['refs/heads/feature'],
          ['refs/remotes/origin'],
          ['FETCH_HEAD']
        ]
      end

      with_them do
        it { expect(described_class.valid_name?(ref_name)).to be true }
      end
    end

    context 'with invalid reference names' do
      where(:ref_name) do
        [
          # From libgit2 C tests (https://github.com/libgit2/libgit2/blob/v1.9.1/tests/libgit2/refs/isvalidname.c)
          ['refs/tags/0.17.0^{}'],
          ['TWO/LEVELS'],
          ['ONE.LEVEL'],
          ['HEAD/'],
          ['NO_TRAILING_UNDERSCORE_'],
          ['_NO_LEADING_UNDERSCORE'],
          ['HEAD/aa'],
          ['lower_case'],
          ['/stupid/name/master'],
          ['/'],
          ['//'],
          [''],
          ['refs/heads/sub.lock/webmatrix'],
          # Forbidden characters and patterns
          ['feature/refs/heads/foo bar'],
          ['feature/~new/'],
          ['feature/^new/'],
          ['feature/:new/'],
          ['feature/?new/'],
          ['feature/*new/'],
          ['feature/[new/'],
          ['feature/new/'],
          ['feature/new.'],
          ['feature\@{'],
          ['feature\new'],
          ['feature//new'],
          ['feature new'],
          ['refs/heads/'],
          ['refs/remotes/'],
          ['-'],
          ['-branch'],
          ['+foo:bar'],
          ['foo:bar'],
          ['.tag'],
          ['my branch'],
          ["\xA0\u0000\xB0"],
          # ASCII control characters (0-31)
          ["refs/heads/feature\x00branch"], # NULL (0)
          ["refs/heads/feature\x01branch"], # SOH (1)
          ["refs/heads/feature\x02branch"], # STX (2)
          ["refs/heads/feature\x03branch"], # ETX (3)
          ["refs/heads/feature\x04branch"], # EOT (4)
          ["refs/heads/feature\x05branch"], # ENQ (5)
          ["refs/heads/feature\x06branch"], # ACK (6)
          ["refs/heads/feature\x07branch"], # BEL (7)
          ["refs/heads/feature\x08branch"], # BS (8)
          ["refs/heads/feature\x09branch"], # TAB (9)
          ["refs/heads/feature\x0Abranch"], # LF (10)
          ["refs/heads/feature\x0Bbranch"], # VT (11)
          ["refs/heads/feature\x0Cbranch"], # FF (12)
          ["refs/heads/feature\x0Dbranch"], # CR (13)
          ["refs/heads/feature\x0Ebranch"], # SO (14)
          ["refs/heads/feature\x0Fbranch"], # SI (15)
          ["refs/heads/feature\x10branch"], # DLE (16)
          ["refs/heads/feature\x11branch"], # DC1 (17)
          ["refs/heads/feature\x12branch"], # DC2 (18)
          ["refs/heads/feature\x13branch"], # DC3 (19)
          ["refs/heads/feature\x14branch"], # DC4 (20)
          ["refs/heads/feature\x15branch"], # NAK (21)
          ["refs/heads/feature\x16branch"], # SYN (22)
          ["refs/heads/feature\x17branch"], # ETB (23)
          ["refs/heads/feature\x18branch"], # CAN (24)
          ["refs/heads/feature\x19branch"], # EM (25)
          ["refs/heads/feature\x1Abranch"], # SUB (26)
          ["refs/heads/feature\x1Bbranch"], # ESC (27)
          ["refs/heads/feature\x1Cbranch"], # FS (28)
          ["refs/heads/feature\x1Dbranch"], # GS (29)
          ["refs/heads/feature\x1Ebranch"], # RS (30)
          ["refs/heads/feature\x1Fbranch"], # US (31)
          ["refs/heads/feature\x7Fbranch"], # DEL (127)
          # Control characters in different positions
          ["\x00refs/heads/feature"], # At start
          ["refs/heads/feature\x00"], # At end
          ["refs/\x00heads/feature"], # In middle segment
          ["refs/heads/\x1Ffeature"], # US character in segment
          # Common problematic characters that should be caught
          ["refs/heads/feature\tbranch"], # TAB
          ["refs/heads/feature\nbranch"], # Newline
          ["refs/heads/feature\rbranch"], # Carriage return
          # Edge cases
          ["\x7F"], # Single DEL character
          ["\x00\x1F\x7F"], # Multiple control chars
          ["feature\x08\x7Fbranch"] # Backspace + DEL
        ]
      end

      with_them do
        it { expect(described_class.valid_name?(ref_name)).to be false }
      end
    end
  end

  describe '.validate' do
    it { expect(described_class.validate('feature/new')).to be true }
    it { expect(described_class.validate('implement_@all')).to be true }
    it { expect(described_class.validate('my_new_feature')).to be true }
    it { expect(described_class.validate('my-branch')).to be true }
    it { expect(described_class.validate('#1')).to be true }
    it { expect(described_class.validate('feature/refs/heads/foo')).to be true }
    it { expect(described_class.validate('feature/~new/')).to be false }
    it { expect(described_class.validate('feature/^new/')).to be false }
    it { expect(described_class.validate('feature/:new/')).to be false }
    it { expect(described_class.validate('feature/?new/')).to be false }
    it { expect(described_class.validate('feature/*new/')).to be false }
    it { expect(described_class.validate('feature/[new/')).to be false }
    it { expect(described_class.validate('feature/new/')).to be false }
    it { expect(described_class.validate('feature/new.')).to be false }
    it { expect(described_class.validate('feature\@{')).to be false }
    it { expect(described_class.validate('feature\new')).to be false }
    it { expect(described_class.validate('feature//new')).to be false }
    it { expect(described_class.validate('feature new')).to be false }
    it { expect(described_class.validate('refs/heads/')).to be false }
    it { expect(described_class.validate('refs/remotes/')).to be false }
    it { expect(described_class.validate('refs/heads/feature')).to be false }
    it { expect(described_class.validate('refs/remotes/origin')).to be false }
    it { expect(described_class.validate('-')).to be false }
    it { expect(described_class.validate('-branch')).to be false }
    it { expect(described_class.validate('+foo:bar')).to be false }
    it { expect(described_class.validate('foo:bar')).to be false }
    it { expect(described_class.validate('.tag')).to be false }
    it { expect(described_class.validate('my branch')).to be false }
    it { expect(described_class.validate("\xA0\u0000\xB0")).to be false }
    it { expect(described_class.validate("")).to be false }
    it { expect(described_class.validate(nil)).to be false }
    it { expect(described_class.validate('HEAD')).to be false }

    context 'when skip_head_ref_check is true' do
      it { expect(described_class.validate('HEAD', skip_head_ref_check: true)).to be true }
    end
  end

  describe '.validate_merge_request_branch' do
    it { expect(described_class.validate_merge_request_branch('HEAD')).to be true }
    it { expect(described_class.validate_merge_request_branch('feature/new')).to be true }
    it { expect(described_class.validate_merge_request_branch('implement_@all')).to be true }
    it { expect(described_class.validate_merge_request_branch('my_new_feature')).to be true }
    it { expect(described_class.validate_merge_request_branch('my-branch')).to be true }
    it { expect(described_class.validate_merge_request_branch('#1')).to be true }
    it { expect(described_class.validate_merge_request_branch('feature/refs/heads/foo')).to be true }
    it { expect(described_class.validate_merge_request_branch('feature/~new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/^new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/:new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/?new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/*new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/[new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/new/')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature/new.')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature\@{')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature\new')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature//new')).to be false }
    it { expect(described_class.validate_merge_request_branch('feature new')).to be false }
    it { expect(described_class.validate_merge_request_branch('refs/heads/master')).to be true }
    it { expect(described_class.validate_merge_request_branch('refs/heads/')).to be false }
    it { expect(described_class.validate_merge_request_branch('refs/remotes/')).to be false }
    it { expect(described_class.validate_merge_request_branch('-')).to be false }
    it { expect(described_class.validate_merge_request_branch('-branch')).to be false }
    it { expect(described_class.validate_merge_request_branch('+foo:bar')).to be false }
    it { expect(described_class.validate_merge_request_branch('foo:bar')).to be false }
    it { expect(described_class.validate_merge_request_branch('.tag')).to be false }
    it { expect(described_class.validate_merge_request_branch('my branch')).to be false }
    it { expect(described_class.validate_merge_request_branch("\xA0\u0000\xB0")).to be false }
    it { expect(described_class.validate_merge_request_branch("")).to be false }
    it { expect(described_class.validate_merge_request_branch(nil)).to be false }
  end
end
