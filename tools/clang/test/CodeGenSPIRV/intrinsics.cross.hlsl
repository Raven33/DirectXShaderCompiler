// RUN: %dxc -T vs_6_0 -E main -fcgl  %s -spirv | FileCheck %s

// According to HLSL reference:
// The 'cross' function can only operate on float3 vectors.

// cross(a, b) is a.yzx * b.zxy - a.zxy * b.yzx, emitted as multiplies and a
// subtraction rather than GLSL.std.450 Cross, so that precise can decorate them
// with NoContraction.

// CHECK-NOT: Cross

void main() {
  float3 a,b,c;

// CHECK:      [[a:%[0-9]+]] = OpLoad %v3float %a
// CHECK-NEXT: [[b:%[0-9]+]] = OpLoad %v3float %b
// CHECK-NEXT: [[a_yzx:%[0-9]+]] = OpVectorShuffle %v3float [[a]] [[a]] 1 2 0
// CHECK-NEXT: [[b_zxy:%[0-9]+]] = OpVectorShuffle %v3float [[b]] [[b]] 2 0 1
// CHECK-NEXT: [[a_zxy:%[0-9]+]] = OpVectorShuffle %v3float [[a]] [[a]] 2 0 1
// CHECK-NEXT: [[b_yzx:%[0-9]+]] = OpVectorShuffle %v3float [[b]] [[b]] 1 2 0
// CHECK-NEXT: [[lhs:%[0-9]+]] = OpFMul %v3float [[a_yzx]] [[b_zxy]]
// CHECK-NEXT: [[rhs:%[0-9]+]] = OpFMul %v3float [[a_zxy]] [[b_yzx]]
// CHECK-NEXT: [[c:%[0-9]+]] = OpFSub %v3float [[lhs]] [[rhs]]
// CHECK-NEXT:                 OpStore %c [[c]]
  c = cross(a,b);
}
