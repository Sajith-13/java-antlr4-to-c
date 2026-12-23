package compiler;

import org.antlr.v4.runtime.BaseErrorListener;
import org.antlr.v4.runtime.CharStreams;
import org.antlr.v4.runtime.CommonTokenStream;
import org.antlr.v4.runtime.RecognitionException;
import org.antlr.v4.runtime.Recognizer;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public final class Main {
    private Main() {
    }

    public static void main(String[] args) {
        if (args.length < 1 || args.length > 2 || args[0].equals("--help")) {
            System.out.println(
                    "Java-to-C Source-to-Source Compiler (ANTLR4)\nUsage: java -jar target/java-antlr4-to-C-1.0.0.jar <input.java> [output.c]");
            System.out.println("Supported Java subset is documented in README.md.");
            if (args.length == 0 || args.length > 2)
                System.exit(2);
            return;
        }
        Path input = Path.of(args[0]);
        Path output = args.length == 2 ? Path.of(args[1]) : defaultOutput(input);
        try {
            ErrorCollector errors = new ErrorCollector();
            JavaSubsetLexer lexer = new JavaSubsetLexer(CharStreams.fromPath(input));
            lexer.removeErrorListeners();
            lexer.addErrorListener(errors);
            JavaSubsetParser parser = new JavaSubsetParser(new CommonTokenStream(lexer));
            parser.removeErrorListeners();
            parser.addErrorListener(errors);
            JavaSubsetParser.CompilationUnitContext tree = parser.compilationUnit();
            if (errors.hasErrors()) {
                System.err.println("Compilation failed: " + errors.count + " lexical/syntax error(s).");
                System.exit(1);
            }
            CGenerator generator = new CGenerator();

            Path sourceDirectory = input.toAbsolutePath().getParent();

            try (var files = Files.list(sourceDirectory)) {
                for (Path sourceFile : files
                        .filter(p -> p.toString().endsWith(".java"))
                        .toList()) {

                    JavaSubsetLexer classLexer = new JavaSubsetLexer(CharStreams.fromPath(sourceFile));

                    JavaSubsetParser classParser = new JavaSubsetParser(
                            new CommonTokenStream(classLexer));

                    JavaSubsetParser.CompilationUnitContext classTree = classParser.compilationUnit();

                    generator.registerClass(classTree);
                }
            }

            String headerSource = generator.generateHeader(tree);
            String cSource = generator.generate(tree);

            Path headerOutput = output.resolveSibling(
                    output.getFileName().toString()
                            .replaceFirst("\\.c$", ".h"));

            Files.writeString(headerOutput, headerSource);
            Files.writeString(output, cSource);

            System.out.println("Generated C header: " + headerOutput.toAbsolutePath());
            System.out.println("Generated C source: " + output.toAbsolutePath());
            if (!generator.getWarnings().isEmpty()) {
                for (String warning : generator.getWarnings())
                    System.err.println("Warning: " + warning);
            }
        } catch (IOException e) {
            System.err.println("I/O error: " + e.getMessage());
            System.exit(1);
        } catch (CompileException e) {
            System.err.println("Compilation failed: " + e.getMessage());
            System.exit(1);
        }
    }

    private static Path defaultOutput(Path input) {
        String name = input.getFileName().toString();
        int dot = name.lastIndexOf('.');
        return input.resolveSibling((dot > 0 ? name.substring(0, dot) : name) + ".c");
    }

    private static final class ErrorCollector extends BaseErrorListener {
        int count;

        boolean hasErrors() {
            return count > 0;
        }

        @Override
        public void syntaxError(Recognizer<?, ?> recognizer, Object offendingSymbol, int line,
                int charPositionInLine, String msg, RecognitionException e) {
            count++;
            System.err.printf("%d:%d: %s%n", line, charPositionInLine + 1, msg);
        }
    }
}
