// RUN: %dxc -T cs_6_0 -E main -fcgl  %s -spirv | FileCheck %s
// RUN: %dxc -T cs_6_0 -E main -O3  %s -spirv | FileCheck %s --check-prefix=OPT

// A precise cross product must not be contracted: fusing one product into the
// subtraction keeps that product's rounding error only, so cross(a, -a) would
// not be exactly zero. GLSL.std.450 Cross cannot carry NoContraction, so cross
// is emitted as multiplies and a subtraction, which precise decorates.

// CHECK:      OpDecorate [[p_lhs:%[0-9]+]] NoContraction
// CHECK-NEXT: OpDecorate [[p_rhs:%[0-9]+]] NoContraction
// CHECK-NEXT: OpDecorate [[p_sub:%[0-9]+]] NoContraction
// CHECK-NOT:  OpDecorate {{%[0-9]+}} NoContraction

// OPT-NOT:    Cross
// OPT-COUNT-3: NoContraction

RWStructuredBuffer<float3> buf;

[numthreads(1, 1, 1)]
void main() {
  float3 a = buf[0];
  float3 b = buf[1];

// CHECK:      [[p_lhs]] = OpFMul %v3float
// CHECK-NEXT: [[p_rhs]] = OpFMul %v3float
// CHECK-NEXT: [[p_sub]] = OpFSub %v3float [[p_lhs]] [[p_rhs]]
  precise float3 p = cross(a, b);

// The same cross without precise is not decorated.
// CHECK:      [[i_lhs:%[0-9]+]] = OpFMul %v3float
// CHECK-NEXT: [[i_rhs:%[0-9]+]] = OpFMul %v3float
// CHECK-NEXT: OpFSub %v3float [[i_lhs]] [[i_rhs]]
  float3 i = cross(a, b);

  buf[2] = p;
  buf[3] = i;
}
