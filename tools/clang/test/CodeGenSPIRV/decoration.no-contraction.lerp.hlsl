// RUN: %dxc -T cs_6_0 -E main -fcgl  %s -spirv | FileCheck %s

// A precise lerp must not be contracted. NoContraction would not stop an
// implementation from fusing inside GLSL.std.450 FMix, so lerp is emitted as a
// subtraction, a multiply and an add, which precise decorates.

// CHECK:      OpDecorate [[p_sub:%[0-9]+]] NoContraction
// CHECK-NEXT: OpDecorate [[p_mul:%[0-9]+]] NoContraction
// CHECK-NEXT: OpDecorate [[p_add:%[0-9]+]] NoContraction
// CHECK-NOT:  OpDecorate {{%[0-9]+}} NoContraction

RWStructuredBuffer<float3> buf;

[numthreads(1, 1, 1)]
void main() {
  float3 x = buf[0];
  float3 y = buf[1];
  float3 s = buf[2];

// CHECK:      [[p_sub]] = OpFSub %v3float
// CHECK-NEXT: [[p_mul]] = OpFMul %v3float {{%[0-9]+}} [[p_sub]]
// CHECK-NEXT: [[p_add]] = OpFAdd %v3float {{%[0-9]+}} [[p_mul]]
  precise float3 p = lerp(x, y, s);

// The same lerp without precise is not decorated.
// CHECK:      [[i_sub:%[0-9]+]] = OpFSub %v3float
// CHECK-NEXT: [[i_mul:%[0-9]+]] = OpFMul %v3float {{%[0-9]+}} [[i_sub]]
// CHECK-NEXT: OpFAdd %v3float {{%[0-9]+}} [[i_mul]]
  float3 i = lerp(x, y, s);

  buf[3] = p;
  buf[4] = i;
}
