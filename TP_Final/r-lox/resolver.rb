# frozen_string_literal: true

require_relative 'expression'
require_relative 'statement'
require_relative 'errors'

class Resolver
  FUNCTION_NONE = :none
  FUNCTION_FUNCTION = :function

  def initialize(interpreter)
    @interpreter = interpreter
    @scopes = []
    @current_function = FUNCTION_NONE
  end

  def resolve(statements)
    resolve_statements(statements)
  end

  private

  def resolve_statements(statements)
    statements.each { |s| resolve_statement(s) }
  end

  def resolve_statement(statement)
    case statement
    in FunctionDeclarationStatement
      declare(statement.name)
      define(statement.name)
      resolve_function(statement, FUNCTION_FUNCTION)
    in VariableDeclarationStatement
      declare(statement.name)
      resolve_expression(statement.initializer) if statement.initializer
      define(statement.name)
    in BlockStatement
      begin_scope
      resolve_statements(statement.statements)
      end_scope
    in ExpressionStatement | PrintStatement then resolve_expression(statement.expression)
    in ReturnStatement
      if @current_function == FUNCTION_NONE
        raise LoxResolveError.new("Can't return from top-level code.", line: statement.line)
      end

      resolve_expression(statement.value) if statement.value
    in IfStatement
      resolve_expression(statement.condition)
      resolve_statement(statement.then_branch)
      resolve_statement(statement.else_branch) if statement.else_branch
    in WhileStatement
      resolve_expression(statement.condition)
      resolve_statement(statement.body)
    end
  end

  def resolve_expression(expression)
    case expression
    in VariableExpression
      if !@scopes.empty? && @scopes.last[expression.name.lexeme] == false
        raise LoxResolveError.new(
          "Can't read local variable '#{expression.name.lexeme}' in its own initializer.",
          line: expression.name.line
        )
      end

      resolve_local(expression, expression.name.lexeme)
    in AssignmentExpression
      resolve_expression(expression.value)
      resolve_local(expression, expression.name.lexeme)
    in BinaryExpression | LogicalExpression
      resolve_expression(expression.left)
      resolve_expression(expression.right)
    in UnaryExpression    then resolve_expression(expression.right)
    in GroupingExpression then resolve_expression(expression.expression)
    in LiteralExpression  then nil
    in CallExpression
      resolve_expression(expression.callee)
      expression.arguments.each { |arg| resolve_expression(arg) }
    in TernaryExpression
      resolve_expression(expression.condition)
      resolve_expression(expression.then_branch)
      resolve_expression(expression.else_branch)
    end
  end

  def resolve_local(expression, name)
    @scopes.reverse_each.with_index do |scope, distance|
      next unless scope.key?(name)

      @interpreter.resolve(expression, distance)
      break
    end
  end

  def resolve_function(declaration, function_type)
    enclosing_function = @current_function
    @current_function = function_type
    begin_scope
    declaration.parameters.each do |p|
      declare(p)
      define(p)
    end
    resolve_statements(declaration.body)
    end_scope
    @current_function = enclosing_function
  end

  def begin_scope = @scopes.push({})
  def end_scope   = @scopes.pop

  def declare(name_token)
    return if @scopes.empty?

    scope = @scopes.last
    if scope.key?(name_token.lexeme)
      raise LoxResolveError.new(
        "Variable '#{name_token.lexeme}' already declared in this scope.",
        line: name_token.line
      )
    end

    scope[name_token.lexeme] = false
  end

  def define(name_token)
    return if @scopes.empty?

    @scopes.last[name_token.lexeme] = true
  end
end
