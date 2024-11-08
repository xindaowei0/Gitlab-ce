# frozen_string_literal: true

class FooController < ApplicationController
  layout 'empty'

  def show
    no_cache_headers
    stream_headers
    response.headers['Transfer-Encoding'] = 'chunked'
    render 'foo', stream: true
  end
end

