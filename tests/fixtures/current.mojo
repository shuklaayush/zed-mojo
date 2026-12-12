comptime DefaultCount[T: Intable, count: Int = 4]: Int = count
comptime Generator[ToWrap: __generator_type[Idx: Int] AnyType] = ToWrap
comptime ThinCallback = def(Int) thin -> Int
comptime MlirType = __mlir_type.`!kgen.type`

__mlir_region passthrough(index: Int):
    return index

def c_identity(value: Int) abi("C") -> Int:
    return value

def borrow(ref value: Int) -> ref[value] Int:
    return value

trait Producer[Output: AnyType]:
    def produce(self) raises Error -> Output:
        ...

@fieldwise_init
struct Counter(Copyable):
    var value: Int

    def __init__(out self, *, deinit move: Self):
        self.value = move.value^

    def update(mut self, imm amount: Int) where amount >= 0:
        self.value += amount

__extension Counter:
    def doubled(self) -> Int:
        return self.value * 2

def apply[T: AnyType](value: T, callback: def(T) capturing -> T) raises:
    var closure = lambda (imm item: T) {imm callback} -> T: callback(item)
    _ = closure(value)

def main() raises:
    var `struct` = 1
    var counter = Counter(1)
    counter.update(2)
    print(counter.doubled())

# Current enum, union, pattern matching, and constraint syntax.
union Result(ImplicitlyCopyable):
    case success(Int)
    case failure

def unwrap(value: Result) raises -> Int:
    if case .success(var result) = value:
        return result
    raise Error("failure")

def classify(value: Int) -> Int where True else "unreachable":
    comptime match Int:
        case == Int:
            pass
    match value:
        case == 1 | == 2:
            return 1
        case _:
            return 0

@inline(.always)
def vector() -> SIMD[DType.float32, 4]:
    return SIMD[.float32, 4](0)

__async def async_add(lhs: Int, rhs: Int) -> Int:
    return lhs + rhs

__async def async_wrapper() -> Int:
    return __await async_add(1, 2)

enum Transport(Writable):
    case tcp
    case udp

def first_or_zero(values: List[Int]) -> Int:
    guard case .some(index) = values.find(1) else:
        return 0
    guard index > 0 else:
        return -1
    return index

def add(a: Int32, b: Int32) abi(.c) -> Int32:
    return a + b

def lambdas(values: List[Int], limit: Int) -> Int:
    var c_add: def(Int32, Int32) thin abi(.c) -> Int32 = add
    var f = lambda (x: Int) {} -> Int: x + 1
    var below = lambda x {limit}: x < limit
    var describe = lambda n -> String: String(n)
    var total = lambda lhs, rhs: lhs + rhs
    _ = c_add, below, describe, total
    return f(limit)
