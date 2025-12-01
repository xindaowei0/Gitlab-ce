# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Ruby/Rails Commands
- `bundle exec rake spec` - Run Ruby/RSpec tests
- `bin/rspec` - Direct RSpec runner
- `bundle exec rails console` - Start Rails console
- `bundle exec rails server` - Start Rails development server
- `bundle exec rubocop` - Run Ruby linting
- `bundle exec rubocop -A` - Auto-fix Ruby linting issues

### Frontend Commands
- `yarn install` - Install dependencies
- `yarn jest` - Run JavaScript tests
- `yarn lint:eslint` - Run ESLint
- `yarn lint:eslint:fix` - Auto-fix ESLint issues
- `yarn lint:prettier` - Check Prettier formatting
- `yarn lint:prettier:fix` - Auto-fix Prettier formatting
- `yarn lint:stylelint` - Run CSS/SCSS linting
- `yarn webpack` - Build frontend assets
- `yarn webpack-prod` - Production build
- `yarn vite-prod` - Production build with Vite
- `yarn dev-server` - Start webpack dev server
- `yarn storybook:start` - Start Storybook

### Database Commands
- `bundle exec rake db:migrate` - Run database migrations
- `bundle exec rake db:rollback` - Rollback last migration
- `bundle exec rake db:reset` - Reset database
- `bundle exec rake db:seed` - Seed database

### Testing Commands
- `yarn jest:integration` - Run integration tests
- `yarn jest:contract` - Run contract tests
- `bin/rspec spec/models` - Run specific RSpec tests
- `bin/rspec spec/models/user_spec.rb` - Run single test file

## Architecture Overview

GitLab is a monolithic Ruby on Rails application with the following key architectural components:

### Backend Structure
- **Rails App**: Standard Rails structure with MVC pattern
- **API Layer**: REST and GraphQL APIs in `app/controllers/api/` and `app/graphql/`
- **Background Jobs**: Sidekiq workers in `app/workers/`
- **Business Logic**: Service objects in `app/services/`
- **Data Access**: Finders in `app/finders/` for complex queries
- **Authorization**: Policies in `app/policies/` using Pundit pattern
- **Event System**: Domain events in `app/events/`

### Frontend Structure
- **Vue.js 2.x**: Primary frontend framework (transitioning to Vue 3)
- **GraphQL**: Apollo Client for data fetching
- **Webpack/Vite**: Asset bundling (transitioning from Webpack to Vite)
- **SCSS**: Styling with component-scoped styles
- **Jest**: JavaScript testing framework

### Database Architecture
- **PostgreSQL**: Primary database
- **ClickHouse**: Analytics database
- **Redis**: Caching, sessions, and background job queue
- **Migrations**: Standard Rails migrations + ClickHouse migrations

### Key Directories
- `app/` - Rails application code
- `config/` - Configuration files
- `lib/` - Shared libraries and utilities
- `spec/` - RSpec tests
- `db/` - Database migrations and schema
- `ee/` - GitLab Enterprise Edition features
- `gems/` - Custom gems
- `vendor/gems/` - Vendored gems

### GitLab-Specific Patterns
- **Bounded Contexts**: Feature organization in `config/bounded_contexts.yml`
- **Feature Flags**: Feature toggles system
- **Service Classes**: Business logic encapsulation with clear interfaces
- **Finder Classes**: Complex query encapsulation
- **Policy Classes**: Authorization logic
- **Serializer Classes**: Data serialization for APIs
- **Worker Classes**: Background job processing

### Development Environment
- Uses GitLab Development Kit (GDK) for local development
- Ruby 3.2.5, Rails 7.x
- Node.js for frontend tooling
- PostgreSQL 16.5+, Redis 6.0+

### Testing Strategy
- RSpec for Ruby/Rails tests
- Jest for JavaScript tests
- Feature tests with Capybara
- GraphQL tests
- Contract tests for API compatibility

### Code Quality Tools
- RuboCop for Ruby linting
- ESLint for JavaScript linting
- Prettier for code formatting
- Stylelint for CSS/SCSS
- Danger for automated code review

## Important Files
- `Gemfile` - Ruby dependencies
- `package.json` - JavaScript dependencies
- `config/routes.rb` - Rails routing
- `config/application.rb` - Rails application configuration
- `app/controllers/application_controller.rb` - Base controller
- `app/models/application_record.rb` - Base model