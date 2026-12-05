# frozen_string_literal: true

require 'minitest/autorun'
require 'stringio'
require_relative '../r-lox/scanner'
require_relative '../r-lox/parser'
require_relative '../r-lox/debugger'

class DebuggerIntegrationTest < Minitest::Test
  FIXTURE_DIR = File.expand_path('../integration-test', __dir__)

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

  def debug_file(filename, *commands)
    source = File.read(File.join(FIXTURE_DIR, filename))
    tty = FakeTTY.new(*commands)
    tokens = Scanner.new(source).scan
    statements = Parser.new(tokens).parse
    debugger = Debugger.new(source, tty: tty)
    program_output, = capture_io { debugger.interpret(statements) }
    [tty.output.string, program_output.chomp]
  end

  # --- continue produces correct program output ---

  def test_hello_world_continue_produces_correct_output
    _, program_out = debug_file('hello-world.lox', 'c')

    assert_equal 'Hola mundo', program_out
  end

  def test_fibonacci_continue_produces_correct_output
    _, program_out = debug_file('fibonacci.lox', 'c')

    assert_equal '55', program_out
  end

  def test_counter_continue_produces_correct_output
    _, program_out = debug_file('counter.lox', 'c')

    assert_equal "1\n2\n3", program_out
  end

  def test_for_sum_continue_produces_correct_output
    _, program_out = debug_file('for_sum.lox', 'c')

    assert_equal '50005000', program_out
  end

  # --- stepping produces correct program output ---

  def test_fibonacci_step_over_produces_correct_output
    # n: fun declaration, n: print fib(10)
    _, program_out = debug_file('fibonacci.lox', 'n', 'n')

    assert_equal '55', program_out
  end

  def test_counter_step_over_produces_correct_output
    # n: var i=1, n: while — enters loop body, nil-from-empty-tty steps through remaining
    _, program_out = debug_file('counter.lox', 'n', 'n')

    assert_equal "1\n2\n3", program_out
  end

  # --- breakpoints ---

  def test_breakpoint_stops_at_correct_line_in_fibonacci
    # fibonacci.lox line 5: print fib(10);
    tty_out, program_out = debug_file('fibonacci.lox', 'b 5', 'c', 'n')

    assert_includes tty_out, 'Breakpoint hit at line 5'
    assert_includes tty_out, '[line 5]'
    assert_equal '55', program_out
  end

  def test_breakpoint_fires_every_iteration_in_counter
    # counter.lox line 3: print i;  — fires once per loop iteration
    tty_out, program_out = debug_file('counter.lox', 'b 3', 'c', 'c', 'c', 'c')

    assert_equal 3, tty_out.scan('Breakpoint hit at line 3').length
    assert_equal "1\n2\n3", program_out
  end

  def test_deleted_breakpoint_does_not_fire
    # Set breakpoint at line 5, delete it, then continue — should run silently
    tty_out, program_out = debug_file('fibonacci.lox', 'b 5', 'd 5', 'c')

    refute_includes tty_out, 'Breakpoint hit'
    assert_equal '55', program_out
  end

  # --- step into ---

  def test_step_into_fibonacci_shows_function_body
    # n: fun declaration, s: step into fib(10) from print statement
    tty_out, = debug_file('fibonacci.lox', 'n', 's', 'c')

    # line 2 is inside fib body: if (n <= 1) { return n; }
    assert_includes tty_out, '[line 2]'
  end

  def test_step_into_shows_local_argument_in_fibonacci
    # Step into fib(10), then info locals — n should be 10
    tty_out, = debug_file('fibonacci.lox', 'n', 's', 'il', 'c')

    assert_includes tty_out, 'n = 10'
  end

  def test_step_into_backtrace_shows_caller_and_callee
    # n: fun decl, s: step into fib(10), bt: show stack
    tty_out, = debug_file('fibonacci.lox', 'n', 's', 'bt', 'c')

    assert_includes tty_out, 'fib'
    assert_includes tty_out, '<main>'
  end

  # --- list ---

  def test_list_shows_current_line_marker_in_fibonacci
    tty_out, = debug_file('fibonacci.lox', 'l', 'c')

    assert_includes tty_out, '=>'
    assert_includes tty_out, 'fun fib(n)'
  end

  def test_list_marks_active_breakpoints_in_source
    # Set breakpoint at line 5, then list — should show B marker
    tty_out, = debug_file('fibonacci.lox', 'b 5', 'l', 'c')

    assert_includes tty_out, 'B '
  end
end
