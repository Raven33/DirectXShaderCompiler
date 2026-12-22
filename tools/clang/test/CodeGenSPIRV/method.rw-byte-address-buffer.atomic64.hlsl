// RUN: %dxc -T cs_6_6 -E main -fcgl %s -spirv | FileCheck %s
// RUN: %dxc -T cs_6_6 -E main %s -spirv -fspv-target-env=vulkan1.3 | FileCheck %s --check-prefix=VK13

// The Shader Model 6.6 64-bit RWByteAddressBuffer atomics. A RWByteAddressBuffer
// is an array of 32-bit unsigned integers, so the 64-bit forms access it through
// an untyped access chain that views it as an array of 64-bit integers.

// CHECK-DAG: OpCapability Int64Atomics
// CHECK-DAG: OpCapability UntypedPointersKHR
// CHECK-DAG: OpExtension "SPV_KHR_untyped_pointers"

// CHECK-DAG: OpDecorate %_runtimearr_ulong ArrayStride 8
// CHECK-DAG: OpMemberDecorate %type_RWByteAddressBuffer_uint64 0 Offset 0
// CHECK-DAG: OpDecorate %type_RWByteAddressBuffer_uint64 BufferBlock
// CHECK-DAG: %type_untyped_pointer = OpTypeUntypedPointerKHR Uniform
// CHECK-DAG: %type_RWByteAddressBuffer_uint64 = OpTypeStruct %_runtimearr_ulong

// The untyped pointer takes the storage class of the buffer.
// VK13: OpCapability UntypedPointersKHR
// VK13: %type_untyped_pointer = OpTypeUntypedPointerKHR StorageBuffer
// VK13: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// VK13: OpAtomicIAdd %ulong [[ptr]] %uint_1 %uint_0

RWByteAddressBuffer myBuffer;

[numthreads(1, 1, 1)]
void main() {
  uint64_t u = 42;
  int64_t s = -3;
  uint64_t ou;
  int64_t os;

// CHECK:      [[off:%[0-9]+]] = OpShiftRightLogical %uint %uint_16 %uint_3
// CHECK-NEXT: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0 [[off]]
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicIAdd %ulong [[ptr]] %uint_1 %uint_0 [[val]]
  myBuffer.InterlockedAdd64(16, u);
// CHECK:      [[off:%[0-9]+]] = OpShiftRightLogical %uint %uint_16 %uint_3
// CHECK-NEXT: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0 [[off]]
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicIAdd %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedAdd64(16, u, ou);

// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicAnd %ulong [[ptr]] %uint_1 %uint_0 [[val]]
  myBuffer.InterlockedAnd64(16, u);
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicAnd %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedAnd64(16, u, ou);

// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicOr %ulong [[ptr]] %uint_1 %uint_0 [[val]]
  myBuffer.InterlockedOr64(16, u);
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicOr %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedOr64(16, u, ou);

// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicXor %ulong [[ptr]] %uint_1 %uint_0 [[val]]
  myBuffer.InterlockedXor64(16, u);
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicXor %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedXor64(16, u, ou);

// Unsigned Min64/Max64.
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicUMin %ulong [[ptr]] %uint_1 %uint_0 [[val]]
  myBuffer.InterlockedMin64(24, u);
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicUMax %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedMax64(24, u, ou);

// Signed Min64/Max64: the value is bitcast to the unsigned element type.
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %long %s
// CHECK-NEXT: [[cast:%[0-9]+]] = OpBitcast %ulong [[val]]
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicSMin %ulong [[ptr]] %uint_1 %uint_0 [[cast]]
  myBuffer.InterlockedMin64(32, s);
// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %long %s
// CHECK-NEXT: [[cast:%[0-9]+]] = OpBitcast %ulong [[val]]
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicSMax %ulong [[ptr]] %uint_1 %uint_0 [[cast]]
// CHECK-NEXT: [[back:%[0-9]+]] = OpBitcast %long [[res]]
// CHECK-NEXT:                   OpStore %os [[back]]
  myBuffer.InterlockedMax64(32, s, os);

// CHECK:      [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicExchange %ulong [[ptr]] %uint_1 %uint_0 [[val]]
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedExchange64(40, u, ou);

// CHECK:      [[off:%[0-9]+]] = OpShiftRightLogical %uint %uint_40 %uint_3
// CHECK-NEXT: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0 [[off]]
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT: [[res:%[0-9]+]] = OpAtomicCompareExchange %ulong [[ptr]] %uint_1 %uint_0 %uint_0 [[val]] %ulong_0
// CHECK-NEXT:                   OpStore %ou [[res]]
  myBuffer.InterlockedCompareExchange64(40, 0, u, ou);

// CHECK:      [[off:%[0-9]+]] = OpShiftRightLogical %uint %uint_40 %uint_3
// CHECK-NEXT: [[ptr:%[0-9]+]] = OpUntypedAccessChainKHR %type_untyped_pointer %type_RWByteAddressBuffer_uint64 %myBuffer %uint_0 [[off]]
// CHECK-NEXT: [[val:%[0-9]+]] = OpLoad %ulong %u
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicCompareExchange %ulong [[ptr]] %uint_1 %uint_0 %uint_0 [[val]] %ulong_0
// CHECK-NOT:                    OpStore
  myBuffer.InterlockedCompareStore64(40, 0, u);

// A 32-bit atomic keeps the 32-bit typed access chain.
// CHECK:      [[off:%[0-9]+]] = OpShiftRightLogical %uint %uint_4 %uint_2
// CHECK-NEXT: [[ptr:%[0-9]+]] = OpAccessChain %_ptr_Uniform_uint %myBuffer %uint_0 [[off]]
// CHECK-NEXT:     {{%[0-9]+}} = OpAtomicIAdd %uint [[ptr]] %uint_1 %uint_0 %uint_1
  myBuffer.InterlockedAdd(4, 1u);
}
