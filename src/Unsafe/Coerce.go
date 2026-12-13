package unsafecoerce

import "gopurs/output/gopurs_runtime"

// UnsafeCoerce requires boxed runtime Value for cross-type coercion.
func UnsafeCoerce(x gopurs_runtime.Value) gopurs_runtime.Value {
	return x
}
