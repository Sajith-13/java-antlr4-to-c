# Java-to-C99 Source-to-Source Compiler (ANTLR4 + Java)

A Compiler Design project that reads a documented subset of Java source, parses it with ANTLR4, and generates plain C99 source. The compiler itself is implemented in Java; ANTLR4 generates the lexer and parser from `JavaSubset.g4`; the backend emits `.c` files without a JVM dependency at runtime.

## Technology stack

- **Implementation language:** Java 17
- **Frontend / parser generator:** ANTLR 4.13.2
- **Backend:** Plain C
- **Build:** Maven
- **Native compiler:** GCC or Clang with C support

## Requirements

- JDK 17 or later
- Maven 3.8+
- GCC or Clang (only needed to compile/run generated C)

## Build

From the project root:

```bash
mvn clean package
```

ANTLR-generated sources are created during Maven's `generate-sources` phase from `src/main/antlr4/compiler/JavaSubset.g4`.

## Translate Java to C

```bash
transpile.bat examples/HelloWorld.java
```

This writes `examples/HelloWorld.c` beside the input. Specify an output path if desired:

```bash
transpile.bat examples/ControlFlow.java build/control_flow.c
```

Compile and run the generated C program:

```bash
gcc build/control_flow.c -o build/control_flow
```

On Windows, run `build\control_flow.exe` instead. Create the output directory before passing it as the output path.

## Supported Java subset

- One top-level class per file
- Single-inheritance declaration syntax (`class Child extends Parent`) and a C99 struct layout for the child that embeds the parent struct
- Primitive types: `int`, `short`, `byte`, `long`, `float`, `double`, `boolean`, `char`; plus `String`
- `void` and non-void methods, basic formal parameters, and method calls
- Cross-class static method calls using `ClassName.method(...)`; the generated caller includes the dependency `.c` file
- Local and class fields with optional initializers
- Blocks, variable declarations, assignments and compound assignments
- `if` / `else`, `while`, and classic `for` loops
- `return`
- `System.out.print(...)` and `System.out.println(...)`
- Integer, floating-point, boolean, character and string literals
- Arithmetic, comparison, equality, logical, unary and increment/decrement expressions
- Java line and block comments

## Known limitations

This is an educational subset compiler, **not a compiler for all Java**. The initial inheritance extension recognizes `extends` and emits a C99 struct layout in which a child struct embeds its parent struct. This is a representation of inherited state only: instance allocation, `this`, inherited-field access from methods, constructors, method overriding, dynamic dispatch, and polymorphism are not yet implemented. It also does not implement interfaces, packages/import semantics, generics, arrays as values, exceptions, general object allocation, overloading, Java's full type system, garbage collection, or the Java standard library. `String` is represented as `char *` in C and strings are not automatically allocated or managed. Java integer overflow and some numeric conversion rules can differ from C. The generated output is intended for examples in the supported subset.

Inheritance layout example: translate `examples/Animal.java` first, then `examples/Dog.java`. The generated `Dog` struct embeds an `Animal` value as its `base` member. This demonstrates the C data-layout representation only; it does not make Java instance-method behavior work.

Cross-class calls are a deliberately small prototype feature: translate each dependency class separately, keep its generated `.c` beside the caller's generated `.c`, and compile only the caller's generated C file (the dependencies are included as source). The target method must be a compatible static method. Instance calls, overload resolution, dependency discovery from Java source directories, and cyclic dependencies are not supported. Avoid including dependency classes that define their own `main` function. Include guards prevent repeated inclusion within one C translation unit, but do not make cyclic dependencies safe.

The grammar recognizes package/import declarations for parsing convenience, but they do not affect generated C. The symbol table currently performs basic scope tracking and emits shadowing warnings; semantic checks are not a complete Java type checker.

## Project structure

```text
java-antlr4-to-c99/
├── pom.xml
├── README.md
├── PROJECT_REPORT.md
├── src/main/antlr4/compiler/JavaSubset.g4
├── src/main/java/compiler/
│   ├── Main.java
│   ├── CGenerator.java
│   └── CompileException.java
├── examples/
│   │
│   └── ...
└── tests/
    └── manual-test-plan.md
```

## Compiler pipeline

1. **Lexical analysis:** ANTLR's generated lexer recognizes keywords, identifiers, literals, operators and punctuation.
2. **Syntax analysis:** ANTLR's generated parser validates the source against the supported grammar and creates a parse tree.
3. **Semantic bookkeeping:** the generator tracks declarations and scopes and maps supported Java types to C types.
4. **Code generation:** the visitor converts declarations, statements, expressions and print calls into C.
5. **Native compilation:** GCC/Clang compiles the generated C independently of Java and the JVM.
