require 'minitest/autorun'
require_relative '../r-lox/scanner'
require_relative '../r-lox/parser'
require_relative '../r-lox/interpreter'
require_relative '../r-lox/errors'

def rlox_output(source)
  tokens = Scanner.new(source).scan
  statements = Parser.new(tokens).parse
  interpreter = Interpreter.new
  output, = capture_io { interpreter.interpret(statements) }
  output.chomp
end

class FunctionTest < Minitest::Test
  def test_function_call
    assert_equal('3', rlox_output('fun sum(a, b) { return a + b; } print sum(1, 2);'))
  end

  def test_function_returns_nil_without_return
    assert_equal('nil', rlox_output('fun nothing() {} print nothing();'))
  end

  def test_early_return
    assert_equal('1', rlox_output('fun f(x) { if (x > 0) { return 1; } return -1; } print f(5);'))
  end

  def test_function_no_parameters
    assert_equal('hello', rlox_output('fun greet() { return "hello"; } print greet();'))
  end

  def test_function_redefinition
    assert_equal('2', rlox_output('fun f() { return 1; } fun f() { return 2; } print f();'))
  end

  def test_procedure
    assert_equal('hello', rlox_output('fun f() { print "hello"; } f();'))
  end

  def test_closure
    assert_equal('10', rlox_output('var x = 10; fun f() { return x; } print f();'))
  end

  def test_arity_mismatch_raises
    assert_raises(LoxRuntimeError) { rlox_output('fun f(a, b) { return a + b; } f(1);') }
  end

  def test_call_non_function_raises
    assert_raises(LoxRuntimeError) { rlox_output('var x = 42; x();') }
  end

  def test_function_recursion
    assert_equal('120', rlox_output('fun fact(n) { if (n <= 1) { return 1; } return n * fact(n - 1); } print fact(5);'))
  end

  def test_local_scope_isolation
    assert_equal('10', rlox_output('var x = 10; fun f() { var x = 99; } f(); print x;'))
  end
end
