module Test.Main where

import Prelude

import Data.Foldable (intercalate)
import Effect (Effect)
import Effect.Console (log)
import Test.Assert (assertEqual)
import Unsafe.Coerce (unsafeCoerce)

newtype Foo = Foo String
newtype Bar = Bar String
newtype IntBox = IntBox Int
newtype NumBox = NumBox Number
newtype BoolBox = BoolBox Boolean
newtype CharBox = CharBox Char
newtype RecBox = RecBox { a :: Int, b :: String }

-- | The two newtypes `Foo` and `Bar` have the same runtime representation,
-- | so it is safe to coerce one into the other directly.
coerceFoo :: Foo -> Bar
coerceFoo = unsafeCoerce

-- | It is also safe to coerce entire collections, without having to map over
-- | individual elements.
coerceFoos :: forall f. Functor f => f Foo -> f Bar
coerceFoos = unsafeCoerce

main :: Effect Unit
main = do
  -- Newtype and Functor collection coercion
  let unBar (Bar s) = s
  let coerced = coerceFoos [Foo "Hello", Foo " ", Foo "World"]
  let joined = intercalate "" (map unBar coerced)
  assertEqual { actual: joined, expected: "Hello World" }
  assertEqual { actual: unBar (coerceFoo (Foo "abc")), expected: "abc" }
  log joined

  -- Primitive coercion through newtypes and identity
  let IntBox i = unsafeCoerce 42 :: IntBox
  assertEqual { actual: i, expected: 42 }
  assertEqual { actual: (unsafeCoerce (IntBox (-7)) :: Int), expected: -7 }

  let NumBox n = unsafeCoerce 3.5 :: NumBox
  assertEqual { actual: n, expected: 3.5 }

  let BoolBox b = unsafeCoerce true :: BoolBox
  assertEqual { actual: b, expected: true }

  let CharBox c = unsafeCoerce 'z' :: CharBox
  assertEqual { actual: c, expected: 'z' }

  assertEqual { actual: (unsafeCoerce "plain" :: String), expected: "plain" }

  -- Record coercion
  let RecBox rec = unsafeCoerce { a: 10, b: "ok" } :: RecBox
  assertEqual { actual: rec, expected: { a: 10, b: "ok" } }
  let rawRec = unsafeCoerce { a: IntBox 99, b: Foo "hi" } :: { a :: Int, b :: String }
  assertEqual { actual: rawRec, expected: { a: 99, b: "hi" } }

  -- Function coercion
  let f :: Int -> String
      f x = "v=" <> show x
  let fBoxed = unsafeCoerce f :: IntBox -> Foo
  let Foo out = fBoxed (IntBox 123)
  assertEqual { actual: out, expected: "v=123" }

  -- Array coercion
  let intBoxes = unsafeCoerce [1, 2, 3] :: Array IntBox
  assertEqual { actual: map (\(IntBox x) -> x) intBoxes, expected: [1, 2, 3] }
  let coercedRecs = unsafeCoerce [{ x: Foo "a" }, { x: Foo "b" }] :: Array { x :: String }
  assertEqual { actual: coercedRecs, expected: [{ x: "a" }, { x: "b" }] }
