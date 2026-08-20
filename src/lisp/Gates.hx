package lisp;

import lisp.Sexpr;

class Gates {
	private static final VALID_NODE_TYPES = ["frame", "text", "rect", "button", "input", "image", "stack", "container"];

	public static function validate(ast:Sexpr):Sexpr {
		var errors:Array<Sexpr> = [];
		validateRecursive(ast, "root", errors);

		if (errors.length == 0) {
			return LMap([{key: LKeyword("ok"), val: LBool(true)}]);
		} else {
			return LMap([
				{key: LKeyword("ok"), val: LBool(false)},
				{key: LKeyword("errors"), val: LVector(errors)}
			]);
		}
	}

	private static function validateRecursive(ast:Sexpr, path:String, errors:Array<Sexpr>):Void {
		switch (ast) {
			case LNil:
				errors.push(LMap([
					{key: LKeyword("path"), val: LString(path)},
					{key: LKeyword("msg"), val: LString("AST cannot be nil")}
				]));

			case LList(items):
				if (items.length == 0) {
					errors.push(LMap([
						{key: LKeyword("path"), val: LString(path)},
						{key: LKeyword("msg"), val: LString("Empty expression list")}
					]));
				} else {
					for (idx in 0...items.length) {
						validateRecursive(items[idx], '$path[$idx]', errors);
					}
				}

			case LMap(pairs):
				var kindVal:String = null;
				var typeVal:String = null;
				var childrenExpr:Sexpr = null;

				for (idx in 0...pairs.length) {
					var p = pairs[idx];
					var keyStr = switch (p.key) {
						case LKeyword(k), LString(k): k;
						case _:
							errors.push(LMap([
								{key: LKeyword("path"), val: LString('$path.keys[$idx]')},
								{key: LKeyword("msg"), val: LString("Map keys must be keywords or strings")}
							]));
							"";
					};

					if (keyStr == "kind") {
						kindVal = switch (p.val) {
							case LKeyword(k), LString(k): k;
							case _: "";
						};
					} else if (keyStr == "type") {
						typeVal = switch (p.val) {
							case LKeyword(t), LString(t): t;
							case _: "";
						};
					} else if (keyStr == "children") {
						childrenExpr = p.val;
					}
				}

				if (kindVal == "node") {
					if (typeVal == null || typeVal == "") {
						errors.push(LMap([
							{key: LKeyword("path"), val: LString('$path.type')},
							{key: LKeyword("msg"), val: LString("Valoric AST node must specify a valid :type")}
						]));
					} else if (VALID_NODE_TYPES.indexOf(typeVal) == -1) {
						errors.push(LMap([
							{key: LKeyword("path"), val: LString('$path.type')},
							{key: LKeyword("msg"), val: LString('Unknown Valoric NodeKind type: :$typeVal')}
						]));
					}

					if (childrenExpr != null) {
						switch (childrenExpr) {
							case LVector(arr), LList(arr):
								for (idx in 0...arr.length) {
									validateRecursive(arr[idx], '$path.children[$idx]', errors);
								}
							case _:
								errors.push(LMap([
									{key: LKeyword("path"), val: LString('$path.children')},
									{key: LKeyword("msg"), val: LString(":children must be a vector or list of nodes")}
								]));
						}
					}
				}

			case LVector(items):
				for (idx in 0...items.length) {
					validateRecursive(items[idx], '$path[$idx]', errors);
				}

			case _:
		}
	}
}
