# frozen_string_literal: true

require 'minitest/autorun'
require 'stringio'
require_relative '../r-lox/scanner'
require_relative '../r-lox/parser'
require_relative '../r-lox/debugger'

class DebuggerTest < Minitest::Test
  class FakeTTY
    attr_reader :output

    def initialize(*commands)
      @input  = StringIO.new("#{commands.join("\n")}\n")
      @output = StringIO.new
    end

    def gets           = @input.gets
    def puts(str = '') = @output.puts(str)
    def print(str)     = @output.print(str)
    def flush          = nil
  end

  def debug_run(source, *commands)
    tty = FakeTTY.new(*commands)
    tokens = Scanner.new(source).scan
    statements = Parser.new(tokens).parse
    debugger = Debugger.new(source, tty: tty)
    program_output, = capture_io { debugger.interpret(statements) }
    [tty.output.string, program_output]
  end

  def test_shows_current_line_at_each_step
    source = "var x = 1;\nvar y = 2;"
    tty_out, = debug_run(source, 'n', 'n')

    assert_includes tty_out, '[line 1] var x = 1;'
    assert_includes tty_out, '[line 2] var y = 2;'
  end

  def test_program_output_works_during_debug
    _, program_out = debug_run('print 42;', 'n')

    assert_includes program_out, '42'
  end

  def test_continue_runs_remaining_statements_silently
    source = "var x = 1;\nvar y = 2;\nprint x + y;"
    tty_out, program_out = debug_run(source, 'c')

    assert_includes tty_out, '[line 1]'
    refute_includes tty_out, '[line 2]'
    assert_includes program_out, '3'
  end

  def test_breakpoint_stops_continue
    source = "var x = 1;\nvar y = 2;\nprint x + y;"
    tty_out, = debug_run(source, 'b 3', 'c', 'n')

    assert_includes tty_out, 'Breakpoint set at line 3'
    assert_includes tty_out, 'Breakpoint hit at line 3'
    assert_includes tty_out, '[line 3]'
  end

  def test_info_locals_shows_current_scope_variables
    source = "var x = 42;\nvar y = 1;"
    tty_out, = debug_run(source, 'n', 'il', 'n')

    assert_includes tty_out, 'x = 42'
  end

  def test_info_locals_via_full_command
    source = "var score = 99;\nvar name = \"lox\";"
    tty_out, = debug_run(source, 'n', 'info locals', 'n')

    assert_includes tty_out, 'score = 99'
  end

  def test_info_breakpoints_lists_set_breakpoints
    source = "var x = 1;\nvar y = 2;"
    tty_out, = debug_run(source, 'b 2', 'i b', 'c')

    assert_includes tty_out, 'Breakpoint set at line 2'
    assert_includes tty_out, 'line 2'
  end

  def test_delete_breakpoint_removes_it
    source = "var x = 1;\nvar y = 2;"
    tty_out, = debug_run(source, 'b 2', 'd 2', 'i b', 'n')

    assert_includes tty_out, 'Breakpoint at line 2 removed'
    assert_includes tty_out, 'No breakpoints set'
  end

  def test_list_shows_source_context_with_current_line_marker
    source = "var x = 1;\nvar y = 2;\nvar z = 3;"
    tty_out, = debug_run(source, 'l', 'n')

    assert_includes tty_out, '=>'
    assert_includes tty_out, 'var x = 1;'
  end

  def test_help_lists_commands
    tty_out, = debug_run('var x = 1;', 'h', 'n')

    assert_includes tty_out, 'Commands:'
    assert_includes tty_out, 'step'
    assert_includes tty_out, 'continue'
  end

  def test_unknown_command_shows_error
    tty_out, = debug_run('var x = 1;', 'xyz', 'n')

    assert_includes tty_out, "Unknown command 'xyz'"
  end

  def test_step_into_enters_function_body
    source = "fun add(a, b) {\n  return a + b;\n}\nadd(1, 2);"
    tty_out, = debug_run(source, 'n', 's', 'n', 'n')

    assert_includes tty_out, '[line 2]'
  end

  def test_next_skips_over_function_body
    source = "fun add(a, b) {\n  return a + b;\n}\nvar r = add(1, 2);\nprint r;"
    tty_out, = debug_run(source, 'n', 'n', 'n')

    refute_includes tty_out, '[line 2]'
    assert_includes tty_out, '[line 4]'
    assert_includes tty_out, '[line 5]'
  end

  def test_backtrace_shows_full_call_stack
    source = "fun greet() {\n  print \"hi\";\n}\ngreet();"
    tty_out, = debug_run(source, 'n', 's', 'bt', 'n', 'n')

    assert_includes tty_out, 'greet'
    assert_includes tty_out, '<main>'
  end

  def test_backtrace_shows_function_arguments
    source = "fun add(a, b) {\n  return a + b;\n}\nadd(10, 20);"
    tty_out, = debug_run(source, 'n', 's', 'bt', 'n', 'n')

    assert_includes tty_out, 'a=10'
    assert_includes tty_out, 'b=20'
  end

  def test_next_stops_at_breakpoints_inside_function
    source = "fun add(a, b) {\n  return a + b;\n}\nvar r = add(1, 2);\nprint r;"
    tty_out, = debug_run(source, 'b 2', 'n', 'n', 'n', 'n')

    assert_includes tty_out, 'Breakpoint hit at line 2'
  end

  def test_invalid_breakpoint_argument_shows_usage
    tty_out, = debug_run('var x = 1;', 'b abc', 'n')

    assert_includes tty_out, 'Usage: break <line>'
  end

  def test_invalid_delete_argument_shows_usage
    tty_out, = debug_run('var x = 1;', 'd abc', 'n')

    assert_includes tty_out, 'Usage: delete <line>'
  end

  def test_delete_nonexistent_breakpoint_shows_message
    tty_out, = debug_run('var x = 1;', 'd 99', 'n')

    assert_includes tty_out, 'No breakpoint at line 99'
  end

  def test_set_var_changes_variable_value
    source = "var x = 1;\nprint x;"
    tty_out, program_out = debug_run(source, 'n', 'set x = 99', 'n')

    assert_includes tty_out, 'x = 99'
    assert_includes program_out, '99'
  end

  def test_set_var_with_var_keyword
    source = "var x = 1;\nprint x;"
    tty_out, program_out = debug_run(source, 'n', 'set var x = 42', 'n')

    assert_includes tty_out, 'x = 42'
    assert_includes program_out, '42'
  end

  def test_set_var_with_expression
    source = "var x = 10;\nprint x;"
    tty_out, program_out = debug_run(source, 'n', 'set x = x + 5', 'n')

    assert_includes tty_out, 'x = 15'
    assert_includes program_out, '15'
  end

  def test_set_var_with_string_value
    source = "var msg = \"hello\";\nprint msg;"
    tty_out, program_out = debug_run(source, 'n', 'set msg = "world"', 'n')

    assert_includes tty_out, 'msg = world'
    assert_includes program_out, 'world'
  end

  def test_set_var_undefined_variable_shows_error
    tty_out, = debug_run('var x = 1;', 'set z = 5', 'n')

    assert_includes tty_out, "Error: Undefined variable 'z'."
  end

  def test_set_var_bad_syntax_shows_usage
    tty_out, = debug_run('var x = 1;', 'set', 'n')

    assert_includes tty_out, 'Usage: set [var] <name> = <expression>'
  end

  def test_set_var_no_equals_shows_usage
    tty_out, = debug_run('var x = 1;', 'set x 5', 'n')

    assert_includes tty_out, 'Usage: set [var] <name> = <expression>'
  end
end
