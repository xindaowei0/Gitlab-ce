# frozen_string_literal: true

describe QA::Resource::User do
  let(:api_resource) do
    {
      id: 1614863,
      name: "GitLab QA",
      username: "gitlab-qa",
      state: "active",
      avatar_url: "https://secure.gravatar.com/avatar/48480c0b001eb59393471858151b0831?s=80\u0026d=identicon",
      web_url: "https://staging.gitlab.com/gitlab-qa",
      created_at: "2017-09-15T13:55:46.789Z",
      bio: "",
      location: "",
      public_email: "1614863-gitlab-qa@users.noreply.staging.gitlab.com",
      skype: "",
      linkedin: "",
      twitter: "",
      website_url: "",
      organization: ""
    }
  end

  describe '#username' do
    it 'generates a default username' do
      expect(subject.username).to match(/qa-user-\w+/)
    end

    it 'is possible to set the username' do
      subject.username = 'johndoe'

      expect(subject.username).to eq('johndoe')
    end
  end

  describe '#password' do
    it 'generates a default password' do
      expect(subject.password).to eq('password')
    end

    it 'is possible to set the password' do
      subject.password = 'secret'

      expect(subject.password).to eq('secret')
    end
  end

  describe '#name' do
    it 'defaults to the username' do
      expect(subject.name).to eq(subject.username)
    end

    it 'retrieves the name from the api_resource to set a name if present' do
      subject.__send__(:api_resource=, api_resource)

      expect(subject.name).to eq(api_resource[:name])
    end

    it 'is possible to set the name' do
      subject.name = 'John Doe'

      expect(subject.name).to eq('John Doe')
    end
  end

  describe '#email' do
    it 'defaults to the username@example.com' do
      expect(subject.email).to eq("#{subject.username}@example.com")
    end

    it 'is possible to set the email' do
      subject.email = 'johndoe@example.com'

      expect(subject.email).to eq('johndoe@example.com')
    end
  end

  describe '#public_email' do
    it 'defaults to email' do
      expect(subject.public_email).to eq(subject.email)
    end

    it 'retrieves the public_email from the api_resource to set a name if present' do
      subject.__send__(:api_resource=, api_resource)

      expect(subject.public_email).to eq(api_resource[:public_email])
    end
  end

  describe '#credentials_given?' do
    context 'when username and email have not been overriden' do
      it 'returns false' do
        expect(subject).not_to be_credentials_given
      end
    end

    it 'returns false even after username and email have been called' do
      # Call #username and #password to ensure this doesn't set their respective
      # instance variable.
      subject.username
      subject.password

      expect(subject).not_to be_credentials_given
    end

    it 'returns false if only the username has been overriden' do
      subject.username = 'johndoe'

      expect(subject).not_to be_credentials_given
    end

    it 'returns false if only the password has been overriden' do
      subject.password = 'secret'

      expect(subject).not_to be_credentials_given
    end

    it 'returns true if both the username and password have been overriden' do
      subject.username = 'johndoe'
      subject.password = 'secret'

      expect(subject).to be_credentials_given
    end
  end
end
