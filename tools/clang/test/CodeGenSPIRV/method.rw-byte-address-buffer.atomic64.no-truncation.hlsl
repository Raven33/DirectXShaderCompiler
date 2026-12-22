// RUN: %dxc -T cs_6_6 -E main %s -spirv -fspv-target-env=vulkan1.3 | FileCheck %s
// RUN: %dxc -T cs_6_6 -E main %s -spirv -fspv-target-env=vulkan1.3 | FileCheck %s --check-prefix=NOTRUNC
// RUN: %dxc -T cs_6_6 -E main %s -spirv -fcgl | FileCheck %s --check-prefix=NOTRUNC

// Regression test: the unsigned RWByteAddressBuffer InterlockedMin64 and
// InterlockedMax64 reach SPIR-V code generation as the 32-bit unsigned opcodes
// (the unsigned_op of the intrinsic table) and used to be silently truncated to
// a 32-bit atomic on a 32-bit element. They must be full 64-bit atomics.

// NOTRUNC-NOT: OpUConvert %uint
// NOTRUNC-NOT: OpAtomicUMin %uint
// NOTRUNC-NOT: OpAtomicUMax %uint
// NOTRUNC:     OpAtomicUMin %ulong
// NOTRUNC-NOT: OpUConvert %uint
// NOTRUNC:     OpAtomicUMax %ulong
// NOTRUNC-NOT: OpUConvert %uint
// NOTRUNC-NOT: OpAtomicUMin %uint
// NOTRUNC-NOT: OpAtomicUMax %uint

// CHECK: %type_untyped_pointer = OpTypeUntypedPointerKHR StorageBuffer

RWByteAddressBuffer buf;

[numthreads(1, 1, 1)]
void main(uint3 id : SV_DispatchThreadID) {
  uint64_t big = (uint64_t(id.x) << 32) | 7;
  uint64_t orig;

// CHECK: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %buf %uint_0 %uint_3
// CHECK: OpAtomicUMin %ulong [[ptr]] %uint_1 %uint_0
  buf.InterlockedMin64(24, big);
// CHECK: OpAtomicUMax %ulong [[ptr]] %uint_1 %uint_0
  buf.InterlockedMax64(24, big, orig);

  buf.Store<uint64_t>(32, orig);
}
