require 'minitest/autorun'
require_relative '../r-lox/environment'
require_relative '../r-lox/errors'

class EnvironmentTest < Minitest::Test
  def test_define_and_get
    environment = Environment.new
    environment.define('x', 42.0)

    assert_in_delta(42.0, environment.get('x'))
  end

  def test_assign
    environment = Environment.new
    environment.define('x', 42.0)
    environment.assign('x', 100.0)

    assert_in_delta(100.0, environment.get('x'))
  end

  def test_enclosing_environment
    global_environment = Environment.new
    global_environment.define('x', 42.0)

    local_environment = Environment.new(enclosing: global_environment)

    assert_in_delta(42.0, local_environment.get('x'))
  end

  def test_assign_in_enclosing_environment
    global_environment = Environment.new
    global_environment.define('x', 42.0)

    local_environment = Environment.new(enclosing: global_environment)
    local_environment.assign('x', 100.0)

    assert_in_delta(100.0, global_environment.get('x'))
  end

  def test_undefined_variable_raises
    environment = Environment.new
    assert_raises(LoxRuntimeError) { environment.get('y') }
  end

  def test_assign_undefined_variable_raises
    environment = Environment.new
    assert_raises(LoxRuntimeError) { environment.assign('y', 50.0) }
  end
end
