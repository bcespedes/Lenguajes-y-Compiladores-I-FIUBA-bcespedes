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

def rlox_evaluate(source)
  tokens = Scanner.new("#{source};").scan
  statements = Parser.new(tokens).parse
  Interpreter.new.interpret(statements)
end

class InterpreterTest < Minitest::Test
  def test_number_literal
    assert_in_delta(42.0, rlox_evaluate('42'))
  end

  def test_string_literal
    assert_equal('Hello, RLox!', rlox_evaluate('"Hello, RLox!"'))
  end

  def test_nil_literal
    assert_nil(rlox_evaluate('nil'))
  end

  def test_true_literal
    assert(rlox_evaluate('true'))
  end

  def test_false_literal
    refute(rlox_evaluate('false'))
  end

  def test_addition
    assert_in_delta(5.0, rlox_evaluate('2 + 3'))
  end

  def test_subtraction
    assert_in_delta(1.0, rlox_evaluate('5 - 4'))
  end

  def test_multiplication
    assert_in_delta(6.0, rlox_evaluate('2 * 3'))
  end

  def test_division
    assert_in_delta(2.0, rlox_evaluate('10 / 5'))
  end

  def test_precedence
    assert_in_delta(14.0, rlox_evaluate('2 + 3 * 4'))
  end

  def test_grouping
    assert_in_delta(20.0, rlox_evaluate('(2 + 3) * 4'))
  end

  def test_negation
    assert_in_delta(-5.0, rlox_evaluate('-5'))
  end

  def test_string_concatenation
    assert_equal('Hello, World!', rlox_evaluate('"Hello, " + "World!"'))
  end

  def test_greater
    assert(rlox_evaluate('5 > 3'))
    refute(rlox_evaluate('3 > 5'))
  end

  def test_less
    assert(rlox_evaluate('3 < 5'))
    refute(rlox_evaluate('5 < 3'))
  end

  def test_equality_numbers
    assert(rlox_evaluate('5 == 5'))
    refute(rlox_evaluate('5 == 3'))
  end

  def test_equality_nil
    assert(rlox_evaluate('nil == nil'))
    refute(rlox_evaluate('nil == false'))
  end

  def test_bang_equal_numbers
    refute(rlox_evaluate('5 != 5'))
    assert(rlox_evaluate('5 != 3'))
  end

  def test_bang_equal_nil
    refute(rlox_evaluate('nil != nil'))
    assert(rlox_evaluate('nil != false'))
  end

  def test_bang_false
    refute(rlox_evaluate('!true'))
  end

  def test_bang_nil
    assert(rlox_evaluate('!nil'))
  end

  def test_bang_true
    refute(rlox_evaluate('!40'))
  end

  def test_and_returns_true
    assert(rlox_evaluate('true and true'))
  end

  def test_and_returns_false
    refute(rlox_evaluate('true and false'))
    refute(rlox_evaluate('false and true'))
    refute(rlox_evaluate('false and false'))
  end

  def test_or_returns_true
    assert(rlox_evaluate('true or true'))
    assert(rlox_evaluate('true or false'))
    assert(rlox_evaluate('false or true'))
  end

  def test_or_returns_false
    refute(rlox_evaluate('false or false'))
  end

  def test_and_returns_value
    assert_in_delta(100.0, rlox_evaluate('42 and 100'))
  end

  def test_or_returns_value
    assert_in_delta(42.0, rlox_evaluate('42 or 100'))
  end

  def test_ternary
    assert_equal('yes', rlox_evaluate('true ? "yes" : "no"'))
    assert_equal('no', rlox_evaluate('false ? "yes" : "no"'))
  end

  def test_type_error_subtraction
    error = assert_raises(LoxRuntimeError) { rlox_evaluate('"hello" - "1"') }
    assert_match(/Operands must be numbers/, error.message)
  end

  def test_error_dividion_by_zero
    assert_raises(LoxRuntimeError) { rlox_evaluate('10 / 0') }
  end

  def test_print_number
    assert_equal('3', rlox_output('print 1 + 2;'))
  end

  def test_print_string
    assert_equal('Hello, RLox!', rlox_output('print "Hello, RLox!";'))
  end

  def test_print_nil
    assert_equal('nil', rlox_output('print nil;'))
  end

  def test_print_true
    assert_equal('true', rlox_output('print true;'))
  end

  def test_print_false
    assert_equal('false', rlox_output('print false;'))
  end

  def test_print_integer
    assert_equal('5', rlox_output('print 5.0;'))
  end

  def test_print_float
    assert_equal('5.5', rlox_output('print 5.5;'))
  end

  def test_variable_declaration
    assert_equal('10', rlox_output('var x = 10; print x;'))
  end

  def test_variable_nil_declaration
    assert_equal('nil', rlox_output('var x; print x;'))
  end

  def test_variable_reassignment
    assert_equal('20', rlox_output('var x = 10; x = 20; print x;'))
  end

  def test_block_scope
    assert_equal("20\n10", rlox_output('var x = 10; { var x = 20; print x; } print x;'))
  end

  def test_closure_over_outer
    assert_equal('20', rlox_output('var x = 10; { x = 20; } print x;'))
  end

  def test_if_true
    assert_equal('then branch', rlox_output('if (true) { print "then branch"; } else { print "else branch"; }'))
  end

  def test_if_false
    assert_equal('else branch', rlox_output('if (false) { print "then branch"; } else { print "else branch"; }'))
  end

  def test_while
    assert_equal("5\n4\n3\n2\n1", rlox_output('var x = 5; while (x > 0) { print x; x = x - 1; }'))
  end

  def test_for
    assert_equal("0\n1\n2\n3\n4\n5\n6\n7\n8\n9", rlox_output('for (var i = 0; i < 10; i = i + 1) { print i; }'))
  end

  def test_undefined_variable
    assert_raises(LoxRuntimeError) { rlox_evaluate('x') }
  end

  def test_return_at_top_level_raises
    assert_raises(LoxResolveError) { rlox_evaluate('return 5') }
  end

  def test_redeclare_local_raises
    assert_raises(LoxResolveError) do
      rlox_output('{ var a = 1; var a = 2; }')
    end
  end

  def test_self_init_raises
    assert_raises(LoxResolveError) do
      rlox_output('{ var a = "outer"; { var a = a; } }')
    end
  end

  def test_for_without_condition
    assert_raises(LoxRuntimeError) do
      rlox_output(
        'for (var i = 0; ; i = i + 1) { print i; if (i >= 2) { break_via_error(); } }'
      )
    end
  end
end
