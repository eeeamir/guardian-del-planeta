"""Correccion de precision en runtime para FBX 3.6, sin editar la instalacion.
XYZ cerca de +/-90 grados amplifica el redondeo quaternion->Euler.
Se calcula Euler con math de doble precision y se reimporta con quaternion.
No se cambia geometria ni se fusionan objetos.
"""
import math
from mathutils import Euler
from io_scene_fbx import fbx_utils,import_fbx
def install():
    cls=fbx_utils.ObjectWrapper
    if getattr(cls,'_guardian_stable',False):return
    original=cls.fbx_object_tx
    def tx(self,scene_data,rest=False,rot_euler_compat=None):
        loc,rot,scale,matrix,matrix_rot=original(self,scene_data,rest,rot_euler_compat)
        r=[[float(matrix[i][j])/float(scale[j]) if abs(scale[j])>1e-15 else float(i==j) for j in range(3)] for i in range(3)]
        cy=math.hypot(r[0][0],r[1][0]);y=math.atan2(-r[2][0],cy)
        z=math.atan2(r[1][0],r[0][0]) if cy>1e-12 else 0.0
        if cy<1e-4:
            x=math.atan2(r[0][1],r[1][1])+z if -r[2][0]>=0 else math.atan2(-r[0][1],r[1][1])-z
        else:x=math.atan2(r[2][1],r[2][2])
        stable=Euler((x,y,z),'XYZ')
        if rot_euler_compat is not None:stable.make_compatible(rot_euler_compat)
        return loc,stable,scale,matrix,matrix_rot
    cls.fbx_object_tx=tx;cls._guardian_stable=True
    old_build=import_fbx.FbxImportHelperNode.build_node_obj
    def build(self,fbx_tmpl,settings):
        obj=old_build(self,fbx_tmpl,settings)
        if obj is not None:
            obj.rotation_mode='QUATERNION'
            obj.matrix_basis=self.get_matrix()
        return obj
    import_fbx.FbxImportHelperNode.build_node_obj=build
