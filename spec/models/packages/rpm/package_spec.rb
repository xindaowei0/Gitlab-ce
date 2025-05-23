# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Rpm::Package, type: :model, feature_category: :package_registry do
  describe 'associations' do
    it { is_expected.to have_one(:rpm_metadatum).inverse_of(:package).class_name('Packages::Rpm::Metadatum') }
  end

  describe '.installable' do
    it_behaves_like 'installable packages', :rpm_package
  end

  describe 'validations' do
    describe '#name' do
      subject { build(:rpm_package) }

      it 'allows accepted values' do
        is_expected.to allow_values('MyPackage', 'My.Package.Mvc', '@My/Package.Name', '1.0.0', 'my.package/name.1.0.0',
          'my-test-package@0.6.4', 'my.app-11.07.2018', 'my/domain/com/my-app').for(:name)
      end

      it 'does not allow unaccepted values' do
        is_expected.not_to allow_values('@@scope/../../package', 'my(dom$$$ain)com.my-app').for(:name)
      end
    end
  end
end
