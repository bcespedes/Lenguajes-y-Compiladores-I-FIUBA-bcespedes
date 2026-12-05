# frozen_string_literal: true

require_relative 'interpreter'
require_relative 'scanner'
require_relative 'parser'
require_relative 'errors'

class Debugger < Interpreter
  Frame = Struct.new(:name, :args, :line)

  CONTEXT_LINES = 5
  PROMPT        = '(rlox) '

  def initialize(source, tty: nil)
    super()
    @source_lines    = source.lines
    @call_stack      = [Frame.new('<main>', {}, nil)]
    @continue        = false
    @step_over_depth = nil
    @breakpoints     = Set.new
    @injected_tty    = tty
    @last_cmd        = nil
    @last_args       = []
  end

  def interpret(statements)
    if @injected_tty
      @tty = @injected_tty
      super
    else
      File.open('/dev/tty', 'r+') do |tty|
        @tty = tty
        super
      end
    end
  end

  def execute(statement)
    return super if statement.is_a?(BlockStatement)

    @call_stack.last.line = statement.line

    if running_silently?
      return super unless @breakpoints.include?(statement.line)

      @continue = false
      @tty.puts "Breakpoint hit at line #{statement.line}"
    end

    @step_over_depth = nil
    print_current_line(statement.line)
    wait_for_command
    super
  end

  private

  def running_silently?
    @continue || (@step_over_depth && @call_stack.length > @step_over_depth)
  end

  def invoke_function(callee, arguments)
    return super unless callee.is_a?(LoxFunction)

    args_map = callee.declaration.parameters.zip(arguments).to_h { |param, val| [param.lexeme, val] }
    @call_stack.push(Frame.new(callee.declaration.name.lexeme, args_map, nil))
    begin
      super
    ensure
      @call_stack.pop
    end
  end

  def print_current_line(line)
    if line.nil?
      @tty.puts '[line ?] (unknown source line)'
    else
      @tty.puts "[line #{line}] #{@source_lines[line - 1]&.rstrip}"
    end
  end

  def wait_for_command
    prompt
    loop do
      raw = @tty.gets&.chomp&.strip
      cmd, *args = raw&.split
      if cmd.nil? && @last_cmd
        cmd  = @last_cmd
        args = @last_args
      end
      break if break_command?(cmd, args)

      prompt
    end
  end

  def break_command?(cmd, args)
    case cmd
    when nil then return false
    when 's', 'step'
      @last_cmd = cmd
      @last_args = args
      return true
    when 'n', 'next'
      @last_cmd = cmd
      @last_args = args
      @step_over_depth = @call_stack.length
      return true
    when 'c', 'continue'
      @last_cmd = cmd
      @last_args = args
      @continue = true
      return true
    when 'q', 'quit'                then exit(0)
    when 'b', 'break'               then add_breakpoint(args.first)
    when 'd', 'delete'              then remove_breakpoint(args.first)
    when 'i', 'info'                then handle_info(args.first)
    when 'il'                       then print_variables
    when 'l', 'list'                then print_source_context(@call_stack.last.line)
    when 'bt', 'backtrace', 'where' then print_backtrace
    when 'set'                      then assign_variable(args)
    when 'h', 'help'                then print_help
    else @tty.puts "Unknown command '#{cmd}'. Type 'h' for help."
    end
    false
  end

  def prompt
    @tty.print PROMPT
    @tty.flush
  end

  def handle_info(subcmd)
    case subcmd
    when 'b', 'breakpoints'
      print_breakpoints
    when 'l', 'locals'
      print_variables
    else
      @tty.puts '  Usage: info breakpoints | info locals'
    end
  end

  def add_breakpoint(line_str)
    line_num = Integer(line_str)
    @breakpoints << line_num
    @tty.puts "  Breakpoint set at line #{line_num}"
  rescue ArgumentError, TypeError
    @tty.puts '  Usage: break <line>'
  end

  def remove_breakpoint(line_str)
    line_num = Integer(line_str)
    if @breakpoints.delete?(line_num)
      @tty.puts "  Breakpoint at line #{line_num} removed"
    else
      @tty.puts "  No breakpoint at line #{line_num}"
    end
  rescue ArgumentError, TypeError
    @tty.puts '  Usage: delete <line>'
  end

  def print_breakpoints
    if @breakpoints.empty?
      @tty.puts '  No breakpoints set'
    else
      @tty.puts '  Breakpoints:'
      @breakpoints.sort.each { |ln| @tty.puts "    line #{ln}  #{@source_lines[ln - 1]&.rstrip}" }
    end
  end

  def print_backtrace
    @tty.puts '  Backtrace:'
    @call_stack.reverse.each_with_index do |frame, index|
      location = frame.line ? " at line #{frame.line}" : ''
      @tty.puts "    ##{index}  #{frame_label(frame)}#{location}"
    end
  end

  def frame_label(frame)
    args_str = frame.args.map { |k, v| "#{k}=#{debug_value(v)}" }.join(', ')
    args_str.empty? ? frame.name : "#{frame.name}(#{args_str})"
  end

  def print_source_context(current_line)
    return @tty.puts '  (no source available)' if current_line.nil?

    first = [current_line - CONTEXT_LINES, 1].max
    last  = [current_line + CONTEXT_LINES, @source_lines.length].min
    width = last.to_s.length

    (first..last).each do |n|
      marker = if n == current_line && @breakpoints.include?(n)
                 'B>'
               elsif n == current_line
                 '=>'
               elsif @breakpoints.include?(n)
                 'B '
               else
                 '  '
               end
      @tty.puts "  #{marker} #{n.to_s.rjust(width)}  #{@source_lines[n - 1]&.rstrip}"
    end
  end

  def print_variables
    vars = @environment.locals
    return if vars.empty?

    @tty.puts '  Variables:'
    vars.each { |name, value| @tty.puts "    #{name} = #{debug_value(value)}" }
  end

  def assign_variable(args)
    words = args.dup
    words.shift if words.first == 'var'

    joined = words.join(' ')
    eq_idx = joined.index('=')

    if eq_idx.nil? || eq_idx.zero?
      @tty.puts '  Usage: set [var] <name> = <expression>'
      return
    end

    name     = joined[0...eq_idx].strip
    expr_str = joined[(eq_idx + 1)..].strip

    unless name.match?(/\A[a-zA-Z_][a-zA-Z0-9_]*\z/) && !expr_str.empty?
      @tty.puts '  Usage: set [var] <name> = <expression>'
      return
    end

    tokens     = Scanner.new("#{expr_str};").scan
    statements = Parser.new(tokens).parse
    value      = evaluate(statements.first.expression)
    @environment.assign(name, value)
    @tty.puts "  #{name} = #{debug_value(value)}"
  rescue LoxError => e
    @tty.puts "  Error: #{e.message}"
    @tty.puts '  Usage: set [var] <name> = <expression>'
  end

  def print_help
    @tty.puts '  Commands:'
    @tty.puts '    s, step              Step into the next statement (follows calls)'
    @tty.puts '    n, next              Step over the next statement (skips calls)'
    @tty.puts '    c, continue          Run until finished or next breakpoint'
    @tty.puts '    b, break <line>      Set a breakpoint at <line>'
    @tty.puts '    d, delete <line>     Remove the breakpoint at <line>'
    @tty.puts '    i b, info breakpoints  List all breakpoints'
    @tty.puts '    il, info locals        List all local variables in the current scope'
    @tty.puts '    set [var] <n> = <e>  Change the value of a variable'
    @tty.puts '    l, list              Show source code around current line'
    @tty.puts '    bt, backtrace, where Show the call stack'
    @tty.puts '    q, quit              Exit the debugger'
    @tty.puts '    h, help              Show this help message'
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
