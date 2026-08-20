package lisp;

enum Sexpr {
	LNil;
	LBool(v:Bool);
	LInt(v:Int);
	LFloat(v:Float);
	LString(v:String);
	LSymbol(name:String);
	LKeyword(name:String);
	LList(items:Array<Sexpr>);
	LVector(items:Array<Sexpr>);
	LMap(pairs:Array<{key:Sexpr, val:Sexpr}>);
	LClosure(params:Array<String>, body:Array<Sexpr>, env:Env);
}

class SexprUtils {
	public static function toString(e:Sexpr):String {
		return switch (e) {
			case LNil: "nil";
			case LBool(v): v ? "true" : "false";
			case LInt(v): '$v';
			case LFloat(v): '$v';
			case LString(v): '"' + v + '"';
			case LSymbol(name): name;
			case LKeyword(name): ":" + name;
			case LList(items):
				"(" + items.map(toString).join(" ") + ")";
			case LVector(items):
				"[" + items.map(toString).join(" ") + "]";
			case LMap(pairs):
				"{" + pairs.map(p -> toString(p.key) + " " + toString(p.val)).join(" ") + "}";
			case LClosure(params, _, _):
				"#<fn [" + params.join(" ") + "]>";
		};
	}

	public static function equals(a:Sexpr, b:Sexpr):Bool {
		return toString(a) == toString(b);
	}
}
