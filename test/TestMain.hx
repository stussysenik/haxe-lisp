package test;

import lisp.Sexpr;
import lisp.Parser;
import lisp.Env;
import lisp.Eval;
import lisp.Gates;

class TestMain {
	static var passCount:Int = 0;
	static var failCount:Int = 0;

	static function print(msg:String) {
		#if sys
		Sys.println(msg);
		#else
		untyped console.log(msg);
		#end
	}

	static function exit(code:Int) {
		#if sys
		Sys.exit(code);
		#else
		if (code != 0) untyped process.exit(code);
		#end
	}

	public static function main() {
		print("========================================");
		print(" Haxe-Lisp Verification Suite");
		print("========================================");

		testParser();
		testEval();
		testFold();
		testGates();

		print("");
		print('Summary: $passCount Passed, $failCount Failed');
		if (failCount > 0) {
			exit(1);
		} else {
			print("All Gates PASSED!");
			exit(0);
		}
	}

	static function assert(cond:Bool, msg:String) {
		if (cond) {
			passCount++;
			print('[PASS] $msg');
		} else {
			failCount++;
			print('[FAIL] $msg');
		}
	}

	static function testParser() {
		print("\n--- Test Parser ---");

		var expr1 = Parser.parseOne("(+ 1 2 3)");
		assert(SexprUtils.toString(expr1) == "(+ 1 2 3)", "Parse basic list");

		var expr2 = Parser.parseOne("[:a :b :c]");
		assert(SexprUtils.toString(expr2) == "[:a :b :c]", "Parse vector");

		var expr3 = Parser.parseOne("{:name \"valoric\" :version 1}");
		assert(SexprUtils.toString(expr3) == '{:name "valoric" :version 1}', "Parse map");

		var expr4 = Parser.parseOne("'(1 2 3)");
		assert(SexprUtils.toString(expr4) == "(quote (1 2 3))", "Parse quote macro");

		var threw = false;
		try {
			Parser.parseOne("(1 2 3");
		} catch (e:Dynamic) {
			threw = true;
		}
		assert(threw, "Unbalanced list throws parse error");
	}

	static function testEval() {
		print("\n--- Test Evaluator ---");

		var env = Eval.createDefaultEnv();

		var res1 = Eval.eval(Parser.parseOne("(+ 10 20 30)"), env);
		assert(SexprUtils.toString(res1) == "60", "Evaluate (+ 10 20 30) => 60");

		Eval.eval(Parser.parseOne("(def x 42)"), env);
		var res2 = Eval.eval(Parser.parseOne("x"), env);
		assert(SexprUtils.toString(res2) == "42", "Evaluate def and symbol lookup");

		var res3 = Eval.eval(Parser.parseOne("(let [a 5 b 10] (+ a b))"), env);
		assert(SexprUtils.toString(res3) == "15", "Evaluate let scope binding");

		var res4 = Eval.eval(Parser.parseOne("(assoc {:x 1} :y 2)"), env);
		assert(SexprUtils.toString(res4) == "{:x 1 :y 2}", "Evaluate map assoc");

		// Test syntax-quote & unquote
		var resSQ = Eval.eval(Parser.parseOne("(let [name \"Valoric\"] `{:app ~name :version 1})"), env);
		assert(SexprUtils.toString(resSQ) == '{:app "Valoric" :version 1}', "Evaluate syntax-quote and unquote");

		// Test fn and defn closures
		var resFn = Eval.eval(Parser.parseOne("((fn [x y] (* x y)) 6 7)"), env);
		assert(SexprUtils.toString(resFn) == "42", "Evaluate anonymous fn closure application");

		Eval.eval(Parser.parseOne("(defn square [n] (* n n))"), env);
		var resDefn = Eval.eval(Parser.parseOne("(square 9)"), env);
		assert(SexprUtils.toString(resDefn) == "81", "Evaluate defn named function application");

		// Test higher-order sequence functions
		var resMap = Eval.eval(Parser.parseOne("(map square [1 2 3 4])"), env);
		assert(SexprUtils.toString(resMap) == "[1 4 9 16]", "Evaluate higher-order map");

		var resFilter = Eval.eval(Parser.parseOne("(filter (fn [n] (= n 2)) [1 2 3 2])"), env);
		assert(SexprUtils.toString(resFilter) == "[2 2]", "Evaluate higher-order filter");

		var resReduce = Eval.eval(Parser.parseOne("(reduce (fn [acc x] (+ acc x)) 10 [1 2 3 4])"), env);
		assert(SexprUtils.toString(resReduce) == "20", "Evaluate higher-order reduce");

		var threwEval = false;
		try {
			Eval.eval(Parser.parseOne("undefined_sym"), env);
		} catch (e:Dynamic) {
			threwEval = true;
		}
		assert(threwEval, "Unbound symbol throws evaluation error");
	}

	static function testFold() {
		print("\n--- Test Fold Engine ---");

		var env = Eval.createDefaultEnv();
		var script = "(fold [{:count 1} {:user \"dev\"} {:count 2}])";
		var res = Eval.eval(Parser.parseOne(script), env);

		assert(SexprUtils.toString(res) == '{:count 2 :user "dev"}', "Fold ledger reduces events deterministically");
	}

	static function testGates() {
		print("\n--- Test Gates ---");

		var validExpr = Parser.parseOne("{:kind :node :type :frame :children [{:kind :node :type :text :value \"Valoric\"}]}");
		var gateRes1 = Gates.validate(validExpr);
		assert(SexprUtils.toString(gateRes1) == "{:ok true}", "Valid Valoric NodeKind AST passes gate");

		var invalidExpr = Parser.parseOne("nil");
		var gateRes2 = Gates.validate(invalidExpr);
		assert(SexprUtils.toString(gateRes2).indexOf(":ok false") != -1, "Nil AST fails gate with path error");

		var invalidNodeExpr = Parser.parseOne("{:kind :node :type :unknown_widget}");
		var gateRes3 = Gates.validate(invalidNodeExpr);
		assert(SexprUtils.toString(gateRes3).indexOf("Unknown Valoric NodeKind type") != -1, "Unknown NodeKind type fails gate validation");
	}
}
