def test_params()
  user_input = params['some_key']
  exec("ls -lah #{user_input}")
end