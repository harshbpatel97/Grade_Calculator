# Class Grade Calculator

A Rails app for working out a class grade from assignment scores and weights.

## Setup

Needs Ruby 3.3 or later.

    bundle install
    bin/rails db:setup
    bin/rails server

Then open http://localhost:3000.

## Tests

    bundle exec rspec
    bundle exec cucumber
