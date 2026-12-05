# frozen_string_literal: true

module TokenType
  TOKEN_LITERAL_CLASSES = [Float, String, TrueClass, FalseClass, NilClass].freeze

  LEFT_PAREN = :LEFT_PAREN
  RIGHT_PAREN = :RIGHT_PAREN
  LEFT_BRACE = :LEFT_BRACE
  RIGHT_BRACE = :RIGHT_BRACE
  COMMA = :COMMA
  MINUS = :MINUS
  SEMICOLON = :SEMICOLON
  QUESTION = :QUESTION
  COLON = :COLON
  PERCENT = :PERCENT
  STAR = :STAR
  SLASH = :SLASH

  NUMBER = :NUMBER

  PLUS = :PLUS
  PLUS_PLUS = :PLUS_PLUS
  EQUAL = :EQUAL
  EQUAL_EQUAL = :EQUAL_EQUAL
  BANG = :BANG
  BANG_EQUAL = :BANG_EQUAL
  GREATER = :GREATER
  GREATER_EQUAL = :GREATER_EQUAL
  LESS = :LESS
  LESS_EQUAL = :LESS_EQUAL

  STRING = :STRING
  IDENTIFIER = :IDENTIFIER

  AND = :AND
  ELSE = :ELSE
  FALSE = :FALSE
  FUN = :FUN
  FOR = :FOR
  IF = :IF
  NIL = :NIL
  OR = :OR
  PRINT = :PRINT
  RETURN = :RETURN
  TRUE = :TRUE
  VAR = :VAR
  WHILE = :WHILE

  TOKEN_KEYWORDS = {
    'and' => AND,
    'else' => ELSE,
    'false' => self::FALSE,
    'fun' => FUN,
    'for' => FOR,
    'if' => IF,
    'nil' => self::NIL,
    'or' => OR,
    'print' => PRINT,
    'return' => RETURN,
    'true' => self::TRUE,
    'var' => VAR,
    'while' => WHILE
  }.freeze

  EOF = :EOF
end
