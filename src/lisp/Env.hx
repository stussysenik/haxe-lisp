package lisp;

import lisp.Sexpr;

class Env {
	private var bindings:Map<String, Sexpr>;
	private var outer:Env;

	public function new(?outer:Env) {
		this.bindings = new Map<String, Sexpr>();
		this.outer = outer;
	}

	public function get(name:String):Sexpr {
		if (bindings.exists(name)) {
			return bindings.get(name);
		}
		if (outer != null) {
			return outer.get(name);
		}
		return LNil;
	}

	public function set(name:String, val:Sexpr):Void {
		bindings.set(name, val);
	}

	public function exists(name:String):Bool {
		if (bindings.exists(name)) return true;
		if (outer != null) return outer.exists(name);
		return false;
	}
}
