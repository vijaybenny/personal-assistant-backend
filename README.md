# Wearwise Backend

Backend API for **Wearwise**, an AI-powered personal styling
application. The API manages user accounts and wardrobe data, and
generates outfit recommendations using the user's wardrobe, preferences,
and relevant contextual information.

## Overview

Wearwise helps users make outfit decisions using items they already own.
The backend is responsible for:

-   User authentication and profile management.
-   Wardrobe item management, including image attachments.
-   AI-powered outfit recommendations based on wardrobe items and user
    preferences.
-   Recommendation history.
-   Optional date, location, and weather context for planned outfits.
-   Fragrance recommendations using perfume items in the user's
    wardrobe.

## Technology

  -----------------------------------------------------------------------
  Area                                Technology
  ----------------------------------- -----------------------------------
  Backend                             Ruby on Rails (API)

  Authentication                      Devise and devise-jwt

  AI recommendations                  Google Gemini

  API serialization                   JSON:API serializers

  Pagination                          Pagy

  Image attachments                   Active Storage

  Database                            PostgreSQL

  Deployment                          Docker container on Vercel
                                      (deployment configuration dependent
                                      on environment)
  -----------------------------------------------------------------------

## Architecture

The application follows a layered Rails service architecture:

``` text
Client (Wearwise mobile app)
          |
          | HTTPS / JSON API
          v
     API Controllers
          |
          v
   Resource Services
          |
          +----------------------+
          |                      |
          v                      v
   Models / Database       AI Orchestration
                                 |
                       +---------+---------+
                       |                   |
                       v                   v
                 Context Builders      Gemini Client
                       |
             +---------+----------+
             |                    |
             v                    v
        Wardrobe Context     Location / Weather
                                 Context
```

-   **Controllers** handle HTTP requests, authentication, parameter
    handling, and response delivery.
-   **Parameter objects** define permitted request attributes.
-   **Resource services** contain reusable resource-level operations and
    coordinate persistence.
-   **AI orchestration** builds recommendation context, constructs
    prompts, calls the AI client, and parses/validates its response.
-   **Serializers** format API resources for client consumption.
-   **Models** own persistence and associations.

Keep controllers thin. Resource-specific business operations belong in
services rather than being implemented directly in controller actions.

## Core capabilities

### Authentication and profiles

The API uses Devise with JWT authentication. Authenticated requests
should send the access token in the `Authorization` header:

``` http
Authorization: Bearer <access-token>
```

Profile data includes the user's name and preferred location. A
preferred location can be used as a fallback when a current location is
not supplied by the client.

### Wardrobe

Wardrobe items belong to a user and can include an attached image.
Supported categories currently include:

-   `shirt`
-   `tshirt`
-   `pant`
-   `shoes`
-   `sandals`
-   `perfume`

Wardrobe items support active/inactive state. Inactive items are
excluded from current recommendation context while historical
recommendation associations can be retained.

### Outfit recommendations

The recommendation flow uses the user's active wardrobe items and the
request context to generate outfit suggestions.

The request can include:

-   Occasion
-   Preferred style
-   Additional preferences
-   Wardrobe item IDs to exclude
-   An optional planned date and time
-   An optional location

When a planned date/time and usable location are available, weather
context can be added to the recommendation prompt. Weather is contextual
input; it should not prevent recommendations if the weather provider is
temporarily unavailable.

Recommendations use existing wardrobe item IDs. The response can include
outfit reasoning, styling tips, and fragrance details. Fragrance item
IDs should refer to perfume items included in the outfit's item IDs.

Recommendation history is stored separately from the generated in-memory
recommendation objects.

## Getting started

### Prerequisites

Install the following before setting up the project:

-   Ruby version compatible with the repository's `.ruby-version` or
    `Gemfile`
-   Bundler
-   PostgreSQL
-   Git

### Setup

Clone the repository and install dependencies:

``` bash
git clone <backend-repository-url>
cd personal-assistant-backend

bundle install
```

Configure the database settings in `config/database.yml` or through the
environment variables used by the application.

Create and migrate the database:

``` bash
bin/rails db:create
bin/rails db:migrate
```

Start the Rails server:

``` bash
bin/rails server
```

The API will normally be available at:

``` text
http://localhost:3000
```

Use the actual host and port configured for your environment.

## Environment configuration

Configure secrets and environment-specific settings outside source
control. The exact variable names must match the application's
configuration.

Common settings include:

  -----------------------------------------------------------------------
  Setting                             Purpose
  ----------------------------------- -----------------------------------
  `RAILS_ENV`                         Rails environment

  `DATABASE_URL`                      PostgreSQL connection URL, if
                                      database configuration uses it

  `SECRET_KEY_BASE`                   Rails secret key base in production

  `GEMINI_API_KEY`                    Google Gemini API credential, if
                                      this is the configured key name

  `DEVISE_JWT_SECRET_KEY`             JWT signing secret, if configured
                                      separately

  Active Storage settings             Credentials and bucket
                                      configuration for the selected
                                      storage service
  -----------------------------------------------------------------------

Do not commit API keys, JWT secrets, database credentials, or storage
credentials to the repository.

## API conventions

-   API endpoints are versioned under the application's API namespace.
-   Authentication is required for protected user and resource
    operations.
-   Request parameters are explicitly permitted through the API
    parameter layer.
-   Resource services return the application's shared API response
    abstraction.
-   Controllers pass service responses through the common
    response-rendering method.
-   Validation and provider errors should be returned with appropriate
    HTTP status codes.

Refer to the route definitions for the authoritative list of endpoints:

``` bash
bin/rails routes
```

## Running tests

Run the test suite with the command configured by the repository. For a
standard Rails test setup:

``` bash
bin/rails test
```

If the project uses RSpec:

``` bash
bundle exec rspec
```

## Deployment notes

The production deployment should use a persistent managed PostgreSQL
database and durable object storage for Active Storage attachments.
Application containers should be treated as stateless; do not rely on
local container files for persistent uploads.

For a container deployment:

-   Build and run the Rails application using the repository's Docker
    configuration.
-   Bind the application server to `0.0.0.0` and the port provided by
    the hosting platform.
-   Supply production secrets through the platform's environment
    configuration.
-   Run database migrations as part of a controlled release process.
-   Configure Active Storage for a persistent object-storage service.
-   Check application logs and provider failures through the deployment
    platform's logging facilities.

Deployment details should be aligned with the actual production
configuration before release.

## Development principles

-   Keep controllers thin and delegate resource operations to services.
-   Reuse resource services rather than creating a separate service
    class for every CRUD action.
-   Keep AI provider communication behind a client abstraction.
-   Keep prompt construction, orchestration, and response parsing as
    separate responsibilities.
-   Validate AI-generated item IDs against the user's available wardrobe
    items before returning recommendations.
-   Treat external AI and weather providers as fallible dependencies and
    handle their errors without exposing secrets or internal details.