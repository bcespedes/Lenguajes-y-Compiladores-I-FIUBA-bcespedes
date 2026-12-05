require_relative 'token_type'
require_relative 'expression'
require_relative 'statement'
require_relative 'errors'

class Parser
  def initialize(tokens)
    @tokens = tokens
    @current = 0
  end

  def parse
    statements = []
    statements.append(statement) until at_end?
    statements
  end

  def statement
    line = peek.line
    return function_declaration(line)   if match?([TokenType::FUN])
    return return_statement(line)       if match?([TokenType::RETURN])
    return variable_declaration(line)   if match?([TokenType::VAR])
    return if_statement(line)           if match?([TokenType::IF])
    return while_statement(line)        if match?([TokenType::WHILE])
    return for_statement(line)          if match?([TokenType::FOR])
    return block_statement(line)        if match?([TokenType::LEFT_BRACE])
    return print_statement(line)        if match?([TokenType::PRINT])

    expression_statement(line)
  end

  def expression_statement(line = nil)
    expression = expression()
    consume(TokenType::SEMICOLON, "Expected ';' after expression.")
    ExpressionStatement.new(expression, line)
  end

  def function_declaration(line = nil)
    name = consume(TokenType::IDENTIFIER, 'Expected function name.')
    consume(TokenType::LEFT_PAREN, "Expected '(' after function name.")

    parameters = []
    until peek.type == TokenType::RIGHT_PAREN
      parameters << consume(TokenType::IDENTIFIER, 'Expected parameter name.')
      break unless match?([TokenType::COMMA])
    end

    consume(TokenType::RIGHT_PAREN, "Expected ')' after parameters.")
    consume(TokenType::LEFT_BRACE, "Expected '{' before function body.")

    body = block
    FunctionDeclarationStatement.new(name, parameters, body, line)
  end

  def return_statement(line = nil)
    value = peek.type == TokenType::SEMICOLON ? nil : expression
    consume(TokenType::SEMICOLON, "Expected ';' after return value.")
    ReturnStatement.new(value, line)
  end

  def print_statement(line = nil)
    value = expression
    consume(TokenType::SEMICOLON, "Expected ';' after value.")
    PrintStatement.new(value, line)
  end

  def variable_declaration(line = nil)
    name = consume(TokenType::IDENTIFIER, 'Expected variable name.')
    initializer = match?([TokenType::EQUAL]) ? expression : nil
    consume(TokenType::SEMICOLON, "Expected ';' after variable declaration.")
    VariableDeclarationStatement.new(name, initializer, line)
  end

  def block_statement(line = nil)
    BlockStatement.new(block, line)
  end

  def block
    statements = []
    statements.append(statement) until peek.type == TokenType::RIGHT_BRACE || at_end?
    consume(TokenType::RIGHT_BRACE, "Expected '}' after block.")
    statements
  end

  def if_statement(line = nil)
    consume(TokenType::LEFT_PAREN, "Expected '(' after 'if'.")
    condition = expression
    consume(TokenType::RIGHT_PAREN, "Expected ')' after if condition.")
    then_branch = statement
    else_branch = match?([TokenType::ELSE]) ? statement : nil
    IfStatement.new(condition, then_branch, else_branch, line)
  end

  def while_statement(line = nil)
    consume(TokenType::LEFT_PAREN, "Expected '(' after 'while'.")
    condition = expression
    consume(TokenType::RIGHT_PAREN, "Expected ')' after condition.")
    body = statement
    WhileStatement.new(condition, body, line)
  end

  def for_statement(line = nil)
    consume(TokenType::LEFT_PAREN, "Expected '(' after 'for'.")
    initializer = if match?([TokenType::SEMICOLON])
                    nil
                  elsif match?([TokenType::VAR])
                    variable_declaration(line)
                  else
                    expression_statement(line)
                  end

    condition = peek.type == TokenType::SEMICOLON ? nil : expression
    consume(TokenType::SEMICOLON, "Expected ';' after for condition.")

    increment = peek.type == TokenType::RIGHT_PAREN ? nil : expression
    consume(TokenType::RIGHT_PAREN, "Expected ')' after for clauses.")

    body = statement
    body = BlockStatement.new([body, ExpressionStatement.new(increment, line)], line) if increment
    condition ||= LiteralExpression.new(true)
    body = WhileStatement.new(condition, body, line)
    body = BlockStatement.new([initializer, body], line) if initializer
    body
  end

  def expression
    assignment
  end

  def assignment
    expression = conditional

    if match?([TokenType::EQUAL])

      unless expression.is_a?(VariableExpression)
        raise LoxSyntaxError.new(
          'Invalid assignment target.',
          line: peek.line
        )
      end

      return AssignmentExpression.new(expression.name, assignment)
    end

    expression
  end

  def conditional
    condition = logical_or

    if match?([TokenType::QUESTION])
      then_branch = expression
      consume(TokenType::COLON, "Expected ':' after then branch of conditional expression.")
      else_branch = conditional
      return TernaryExpression.new(condition, then_branch, else_branch)
    end

    condition
  end

  def logical_or
    expression = logical_and

    while match?([TokenType::OR])
      operator = @tokens[@current - 1]
      right = logical_and
      expression = LogicalExpression.new(expression, operator, right)
    end

    expression
  end

  def logical_and
    expression = equality

    while match?([TokenType::AND])
      operator = @tokens[@current - 1]
      right = equality
      expression = LogicalExpression.new(expression, operator, right)
    end

    expression
  end

  def equality
    expression = comparison

    while match?([TokenType::BANG_EQUAL, TokenType::EQUAL_EQUAL])
      operator = @tokens[@current - 1]
      right = comparison
      expression = BinaryExpression.new(expression, operator, right)
    end

    expression
  end

  def comparison
    expression = term
    while match?([TokenType::GREATER, TokenType::GREATER_EQUAL, TokenType::LESS, TokenType::LESS_EQUAL])
      operator = @tokens[@current - 1]
      right = term
      expression = BinaryExpression.new(expression, operator, right)
    end

    expression
  end

  def term
    expression = factor
    while match?([TokenType::MINUS, TokenType::PLUS])
      operator = @tokens[@current - 1]
      right = factor
      expression = BinaryExpression.new(expression, operator, right)
    end

    expression
  end

  def factor
    expression = unary
    while match?([TokenType::SLASH, TokenType::STAR, TokenType::PERCENT])
      operator = @tokens[@current - 1]
      right = unary
      expression = BinaryExpression.new(expression, operator, right)
    end

    expression
  end

  def unary
    if match?([TokenType::BANG, TokenType::MINUS])
      operator = @tokens[@current - 1]
      right = unary
      return UnaryExpression.new(operator, right)
    end

    call
  end

  def call
    expr = primary

    while match?([TokenType::LEFT_PAREN])
      arguments = []
      unless peek.type == TokenType::RIGHT_PAREN
        arguments << expression
        arguments << expression while match?([TokenType::COMMA])
      end
      consume(TokenType::RIGHT_PAREN, "Expected ')' after arguments.")
      expr = CallExpression.new(expr, arguments)
    end

    expr
  end

  def primary
    if match?([TokenType::FALSE])
      return LiteralExpression.new(false)
    elsif match?([TokenType::TRUE])
      return LiteralExpression.new(true)
    elsif match?([TokenType::NIL])
      return LiteralExpression.new(nil)

    elsif match?([TokenType::NUMBER, TokenType::STRING])
      return LiteralExpression.new(@tokens[@current - 1].literal)
    end

    return VariableExpression.new(@tokens[@current - 1]) if match?([TokenType::IDENTIFIER])

    if match?([TokenType::LEFT_PAREN])

      expression = self.expression
      consume(TokenType::RIGHT_PAREN, "Expected ')' after expression.")
      return GroupingExpression.new(expression)
    end

    raise LoxSyntaxError.new('Expected expression.', line: peek.line)
  end

  def at_end?
    peek.type == TokenType::EOF
  end

  def match?(token_types)
    token_types.each do |token_type|
      if peek.type == token_type
        advance
        return true
      end
    end
    false
  end

  def advance
    token = peek
    @current += 1 unless at_end?
    token
  end

  def peek
    @tokens[@current]
  end

  def consume(token_type, message)
    return advance if peek.type == token_type

    raise LoxSyntaxError.new("#{message} Got '#{peek}' instead.", line: peek.line)
  end
end
