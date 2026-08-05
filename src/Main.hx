package;

import lisp.Sexpr;
import lisp.Parser;
import lisp.Env;
import lisp.Eval;
import lisp.Gates;

class Main {
	public static function main() {
		var args:Array<String> = getArgs();
		var env = Eval.createDefaultEnv();

		if (args.length == 0) {
			printHelp();
			return;
		}

		var i = 0;
		while (i < args.length) {
			var arg = args[i];
			if (arg == "-e" || arg == "--eval") {
				if (i + 1 < args.length) {
					evalCode(args[i + 1], env);
					return;
				} else {
					println("Error: Missing argument for -e / --eval");
					exit(1);
				}
			} else if (arg == "-g" || arg == "--gate") {
				if (i + 1 < args.length) {
					gateFile(args[i + 1]);
					return;
				} else {
					println("Error: Missing argument for -g / --gate");
					exit(1);
				}
			} else if (arg == "-v" || arg == "--version") {
				println("Haxe-Lisp Toolchain v0.1.0-alpha (Nix-Ready, Homoiconic Valoric AST)");
				return;
			} else if (arg == "-h" || arg == "--help") {
				printHelp();
				return;
			} else if (arg == "--repl") {
				runRepl(env);
				return;
			} else {
				runFile(arg, env);
				return;
			}
			i++;
		}
	}

	static function getArgs():Array<String> {
		#if sys
		return Sys.args();
		#elseif js
		var procArgs:Array<String> = untyped process.argv;
		return procArgs.slice(2);
		#else
		return [];
		#end
	}

	static function evalCode(code:String, env:Env):Void {
		var exprs = Parser.parseAll(code);
		var last:Sexpr = LNil;
		for (e in exprs) {
			last = Eval.eval(e, env);
		}
		println(SexprUtils.toString(last));
	}

	static function runFile(path:String, env:Env):Void {
		var content:String = readFile(path);
		if (content == null) {
			println('Error: Cannot read file $path');
			exit(1);
		}
		evalCode(content, env);
	}

	static function gateFile(path:String):Void {
		var content:String = readFile(path);
		if (content == null) {
			println('Error: Cannot read file $path');
			exit(1);
		}
		var ast = Parser.parseOne(content);
		var gateResult = Gates.validate(ast);
		println(SexprUtils.toString(gateResult));
	}

	static function runRepl(env:Env):Void {
		println("Haxe-Lisp REPL v0.1.0");
		println("Type (exit) to quit.");
		#if sys
		while (true) {
			Sys.print("haxe-lisp> ");
			var line = try Sys.stdin().readLine() catch (e:Dynamic) break;
			if (line == "(exit)" || line == "quit") break;
			try {
				evalCode(line, env);
			} catch (e:Dynamic) {
				println('Error: $e');
			}
		}
		#else
		println("Interactive REPL requires sys target. Use 'haxelisp -e \"expr\"' on JS target.");
		#end
	}

	static function readFile(path:String):String {
		#if sys
		if (!sys.FileSystem.exists(path)) return null;
		return sys.io.File.getContent(path);
		#elseif js
		try {
			var fs = untyped require("fs");
			return fs.readFileSync(path, "utf8");
		} catch (e:Dynamic) {
			return null;
		}
		#else
		return null;
		#end
	}

	static function println(msg:String):Void {
		#if sys
		Sys.println(msg);
		#else
		untyped console.log(msg);
		#end
	}

	static function exit(code:Int):Void {
		#if sys
		Sys.exit(code);
		#elseif js
		untyped process.exit(code);
		#end
	}

	static function printHelp():Void {
		println("Usage: haxelisp [options] [file.hl]");
		println("");
		println("Options:");
		println("  -e, --eval <code>    Evaluate inline Lisp S-expression code");
		println("  -g, --gate <file>    Validate AST against path-qualified gate rules");
		println("  --repl               Start interactive Lisp REPL session");
		println("  -v, --version        Show Haxe-Lisp version");
		println("  -h, --help           Show this help manual");
	}
}
