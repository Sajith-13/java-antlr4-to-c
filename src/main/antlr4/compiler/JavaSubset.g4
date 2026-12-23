grammar JavaSubset;

compilationUnit : packageDeclaration? importDeclaration* classDeclaration EOF ;
packageDeclaration : PACKAGE qualifiedName SEMI ;
importDeclaration : IMPORT STATIC? qualifiedName (DOT MUL)? SEMI ;
qualifiedName : Identifier (DOT Identifier)* ;

classDeclaration : modifier* CLASS Identifier (EXTENDS Identifier)? LBRACE classBodyDeclaration* RBRACE ;
classBodyDeclaration : modifier* (methodDeclaration | fieldDeclaration) ;
methodDeclaration : typeOrVoid Identifier LPAREN formalParameters? RPAREN block ;
formalParameters : formalParameter (COMMA formalParameter)* ;
formalParameter : type Identifier (LBRACK RBRACK)? ;
fieldDeclaration : type variableDeclarators SEMI ;
variableDeclarators : variableDeclarator (COMMA variableDeclarator)* ;
variableDeclarator : Identifier (ASSIGN expression)? ;

typeOrVoid : type | VOID ;
type : primitiveType | Identifier | STRING (LBRACK RBRACK)? ;
primitiveType : INT | DOUBLE | FLOAT | LONG | SHORT | BYTE | BOOLEAN | CHAR ;
modifier : PUBLIC | PRIVATE | PROTECTED | STATIC | FINAL ;

block : LBRACE statement* RBRACE ;
statement
    : block                                                       # blockStatement
    | localVariableDeclaration SEMI                                # variableStatement
    | assignment SEMI                                               # assignmentStatement
    | printStatement SEMI                                            # printStatementWrapper
    | IF LPAREN expression RPAREN statement (ELSE statement)?       # ifStatement
    | WHILE LPAREN expression RPAREN statement                      # whileStatement
    | FOR LPAREN forInit? SEMI expression? SEMI forUpdate? RPAREN statement # forStatement
    | RETURN expression? SEMI                                       # returnStatement
    | expression SEMI                                               # expressionStatement
    | SEMI                                                          # emptyStatement
    ;
localVariableDeclaration : type variableDeclarators ;
assignment : expression assignmentOperator expression ;
assignmentOperator : ASSIGN | ADD_ASSIGN | SUB_ASSIGN | MUL_ASSIGN | DIV_ASSIGN ;
forInit : localVariableDeclaration | assignment ;
forUpdate : assignment | expression ;
printStatement : SYSTEM DOT OUT DOT (PRINTLN | PRINT) LPAREN expression? RPAREN ;

expression : logicalOrExpression ;
logicalOrExpression : logicalAndExpression (OR logicalAndExpression)* ;
logicalAndExpression : equalityExpression (AND equalityExpression)* ;
equalityExpression : relationalExpression ((EQUAL | NOT_EQUAL) relationalExpression)* ;
relationalExpression : additiveExpression ((LT | LE | GT | GE) additiveExpression)* ;
additiveExpression : multiplicativeExpression ((ADD | SUB) multiplicativeExpression)* ;
multiplicativeExpression : unaryExpression ((MUL | DIV | MOD) unaryExpression)* ;
unaryExpression : (NOT | ADD | SUB | INC | DEC) unaryExpression | primaryExpression ;
primaryExpression
    : literal
    | NEW Identifier LPAREN argumentList? RPAREN
    | Identifier DOT Identifier LPAREN argumentList? RPAREN
    | Identifier DOT Identifier
    | Identifier LPAREN argumentList? RPAREN
    | Identifier
    | LPAREN expression RPAREN
    | Identifier (INC | DEC)
    ;
argumentList : expression (COMMA expression)* ;
literal : IntegerLiteral | FloatingPointLiteral | TRUE | FALSE | CharacterLiteral | StringLiteral | NULL ;

PACKAGE: 'package'; IMPORT: 'import'; STATIC: 'static'; CLASS: 'class'; EXTENDS: 'extends'; PUBLIC: 'public'; PRIVATE: 'private'; PROTECTED: 'protected'; FINAL: 'final'; VOID: 'void';
INT: 'int'; DOUBLE: 'double'; FLOAT: 'float'; LONG: 'long'; SHORT: 'short'; BYTE: 'byte'; BOOLEAN: 'boolean'; CHAR: 'char'; STRING: 'String';
IF: 'if'; ELSE: 'else'; WHILE: 'while'; FOR: 'for'; RETURN: 'return'; SYSTEM: 'System'; OUT: 'out'; PRINTLN: 'println'; PRINT: 'print';
TRUE: 'true'; FALSE: 'false'; NULL: 'null';
LPAREN: '('; RPAREN: ')'; LBRACE: '{'; RBRACE: '}'; LBRACK: '['; RBRACK: ']'; SEMI: ';'; COMMA: ','; DOT: '.';
ADD_ASSIGN: '+='; SUB_ASSIGN: '-='; MUL_ASSIGN: '*='; DIV_ASSIGN: '/=';
INC: '++'; DEC: '--'; OR: '||'; AND: '&&'; EQUAL: '=='; NOT_EQUAL: '!='; LE: '<='; GE: '>='; ASSIGN: '='; LT: '<'; GT: '>'; ADD: '+'; SUB: '-'; MUL: '*'; DIV: '/'; MOD: '%'; NOT: '!';
FloatingPointLiteral: [0-9]+ '.' [0-9]+ ([eE] [+-]? [0-9]+)? | [0-9]+ [eE] [+-]? [0-9]+;
IntegerLiteral: [0-9]+ [lL]?;
CharacterLiteral: '\'' (EscapeSequence | ~['\\\r\n]) '\'';
StringLiteral: '"' (EscapeSequence | ~["\\\r\n])* '"';
fragment EscapeSequence: '\\' [btnfr"'\\];
NEW: 'new';
Identifier: [a-zA-Z_$] [a-zA-Z0-9_$]*;
LINE_COMMENT: '//' ~[\r\n]* -> skip;
BLOCK_COMMENT: '/*' .*? '*/' -> skip;
WS: [ \t\r\n\u000C]+ -> skip;