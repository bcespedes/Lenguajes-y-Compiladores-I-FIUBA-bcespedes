FROM ruby:3.3-alpine

RUN apk add --no-cache build-base

WORKDIR /app

COPY . .

RUN bundle install

CMD ["ruby", "main.rb"]
