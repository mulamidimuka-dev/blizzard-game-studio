package com.blizzard.maw

import android.opengl.GLES20
import android.opengl.GLSurfaceView
import android.opengl.Matrix
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer
import java.util.Random
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin
import kotlin.math.sqrt

private data class Fish(var x:Float,var y:Float,var z:Float,val size:Float,val speed:Float,var phase:Float,var alive:Boolean=true)
class SeaRenderer(private val input:GameInput):GLSurfaceView.Renderer{
 @Volatile var food=0;private set
 @Volatile var level=1;private set
 @Volatile var depthMeters=12;private set
 @Volatile var growthFraction=0f;private set
 private var program=0;private var aPos=0;private var uMvp=0;private var uColor=0
 private val projection=FloatArray(16);private val view=FloatArray(16);private val model=FloatArray(16);private val mvp=FloatArray(16);private val tmp=FloatArray(16)
 private var sphere:FloatBuffer?=null;private var sphereCount=0;private lateinit var fin:FloatBuffer
 private val random=Random(42);private val fish=ArrayList<Fish>()
 private var last=0L;private var elapsed=0f;private var px=0f;private var py=0f;private var sharkScale=1f;private var sonarTime=0f;private var biteCooldown=0f
 private val vs="attribute vec3 aPosition; uniform mat4 uMVP; void main(){gl_Position=uMVP*vec4(aPosition,1.0);}"
 private val fs="precision mediump float; uniform vec4 uColor; void main(){gl_FragColor=uColor;}"
 override fun onSurfaceCreated(gl:GL10?,config:EGLConfig?){
  GLES20.glClearColor(.012f,.10f,.17f,1f);GLES20.glEnable(GLES20.GL_DEPTH_TEST);GLES20.glDisable(GLES20.GL_CULL_FACE)
  program=link(vs,fs);aPos=GLES20.glGetAttribLocation(program,"aPosition");uMvp=GLES20.glGetUniformLocation(program,"uMVP");uColor=GLES20.glGetUniformLocation(program,"uColor")
  val v=ArrayList<Float>();val rings=12;val slices=18
  for(r in 0 until rings)for(s in 0 until slices){
   val p0=point(r.toFloat()/rings,s.toFloat()/slices);val p1=point((r+1f)/rings,s.toFloat()/slices);val p2=point((r+1f)/rings,(s+1f)/slices);val p3=point(r.toFloat()/rings,(s+1f)/slices)
   v.addAll(p0);v.addAll(p1);v.addAll(p2);v.addAll(p0);v.addAll(p2);v.addAll(p3)
  }
  sphere=buffer(v.toFloatArray());sphereCount=v.size/3
  fin=buffer(floatArrayOf(0f,.72f,0f,-.55f,-.28f,.25f,.55f,-.28f,.25f))
  repeat(34){fish.add(newFish((it%7-3)*2.1f,(it%5-2)*1.1f,7f+it*2.15f))}
 }
 override fun onSurfaceChanged(gl:GL10?,w:Int,h:Int){GLES20.glViewport(0,0,w,h);Matrix.perspectiveM(projection,0,62f,w.toFloat()/max(1,h),.1f,180f)}
 override fun onDrawFrame(gl:GL10?){
  val now=System.nanoTime();val dt=if(last==0L).016f else min(.05f,(now-last)/1_000_000_000f);last=now;elapsed+=dt
  biteCooldown=max(0f,biteCooldown-dt);sonarTime=max(0f,sonarTime-dt)
  val speed=if(input.boost)8.8f else 4.1f
  px=(px+input.steer*dt*5f).coerceIn(-10f,10f);py=(py+input.rise*dt*3.8f).coerceIn(-5.5f,5.5f)
  depthMeters=(12f+max(0f,-py)*17f+level*2f).toInt()
  if(input.sonar)sonarTime=.8f
  if(input.bite&&biteCooldown<=0f){
   biteCooldown=.38f
   val prey=fish.filter{it.alive&&distance(it.x,it.y,it.z,px,py,0f)<3f*sharkScale}.minByOrNull{it.z}
   if(prey!=null){prey.alive=false;food++;if(food%5==0){level++;sharkScale=min(1.85f,sharkScale+.12f)};growthFraction=(food%5)/5f}
  }
  for(f in fish){
   if(!f.alive){f.x=random.nextFloat()*18f-9f;f.y=random.nextFloat()*8f-4f;f.z=38f+random.nextFloat()*22f;f.alive=true;continue}
   f.z-=speed*dt*.72f;val dx=f.x-px;val dy=f.y-py
   if(dx*dx+dy*dy<30f&&f.z<13f){f.x+=(if(dx>=0)1 else -1)*dt*1.7f;f.z+=dt*1.8f}
   f.phase+=dt*f.speed;f.x+=sin(f.phase)*dt*.32f
   if(f.z< -10f){f.z=42f+random.nextFloat()*25f;f.x=random.nextFloat()*18f-9f;f.y=random.nextFloat()*8f-4f}
  }
  GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT or GLES20.GL_DEPTH_BUFFER_BIT)
  Matrix.setLookAtM(view,0,px,py+3.1f,-9.5f,px,py,5f,0f,1f,0f)
  drawWorld(speed);drawShark();fish.filter{it.alive}.forEach{drawFish(it)}
  if(sonarTime>0f){val r=2f+(.8f-sonarTime)*18f;drawSphere(px,py,2f,r,.035f,r,.12f,.85f,.95f,.22f)}
 }
 private fun drawWorld(speed:Float){
  drawSphere(0f,-12.2f,28f,38f,.6f,70f,.055f,.22f,.25f,1f)
  for(i in 0..17){val z=i*5f-(elapsed*speed*.65f)%5f+5f
   for(side in -1..1){val x=side*13.5f+sin(i*2.1f)*1.2f
    drawSphere(x,-8.5f,z,.5f,3.2f,.45f,.035f,.29f,.24f,1f)
    drawSphere(x+.7f,-8f,z+.5f,.42f,2.2f,.4f,.025f,.21f,.23f,1f)
   }
  }
  for(i in 0..10){val z=i*8f-(elapsed*speed*.6f)%8f+4f;drawSphere(sin(i*8f)*10f,8.8f,z,.12f,.12f,.12f,.55f,.83f,.84f,.55f)}
 }
 private fun drawShark(){
  val s=sharkScale;val b=.62f*s
  drawSphere(px,py,0f,b,b*.66f,1.65f*s,.38f,.51f,.56f,1f)
  drawSphere(px,py-.22f*s,.48f*s,b*.83f,.18f*s,.95f*s,.78f,.83f,.82f,1f)
  drawFin(px,py+.46f*s,.15f,.65f*s,.75f*s,.2f,.30f,.35f)
  drawFin(px-.48f*s,py-.05f*s,.25f,-.45f*s,.9f*s,.24f,.34f,.39f)
  drawFin(px+.48f*s,py-.05f*s,.25f,.45f*s,.9f*s,.24f,.34f,.39f)
  drawFin(px,py+.12f*s,-1.48f*s,.55f*s,-.85f*s,.2f,.29f,.34f)
  drawSphere(px-.42f*s,py+.06f*s,.85f*s,.055f,.055f,.055f,.01f,.02f,.025f,1f)
  drawSphere(px+.42f*s,py+.06f*s,.85f*s,.055f,.055f,.055f,.01f,.02f,.025f,1f)
 }
 private fun drawFish(f:Fish){
  val c=if(f.size>.8f)floatArrayOf(.94f,.55f,.24f)else floatArrayOf(.28f,.76f,.82f)
  drawSphere(f.x,f.y,f.z,f.size*.48f,f.size*.36f,f.size*.75f,c[0],c[1],c[2],1f)
  drawFin(f.x,f.y,f.z-f.size*.65f,f.size*.32f,f.size*.5f,f.size*.25f,c[0]*.75f,c[1]*.75f,c[2]*.75f)
 }
 private fun drawFin(x:Float,y:Float,z:Float,sx:Float,sz:Float,r:Float,g:Float,b:Float){drawBuffer(fin,3,transform(x,y,z,sx,.55f,sz),r,g,b,1f)}
 private fun drawSphere(x:Float,y:Float,z:Float,sx:Float,sy:Float,sz:Float,r:Float,g:Float,b:Float,a:Float){val v=sphere?:return;drawBuffer(v,sphereCount,transform(x,y,z,sx,sy,sz),r,g,b,a)}
 private fun transform(x:Float,y:Float,z:Float,sx:Float,sy:Float,sz:Float):FloatArray{val m=FloatArray(16);Matrix.setIdentityM(m,0);Matrix.translateM(m,0,x,y,z);Matrix.scaleM(m,0,sx,sy,sz);return m}
 private fun drawBuffer(buf:FloatBuffer,count:Int,m:FloatArray,r:Float,g:Float,b:Float,a:Float){
  Matrix.multiplyMM(tmp,0,view,0,m,0);Matrix.multiplyMM(mvp,0,projection,0,tmp,0)
  GLES20.glUseProgram(program);GLES20.glEnableVertexAttribArray(aPos);buf.position(0);GLES20.glVertexAttribPointer(aPos,3,GLES20.GL_FLOAT,false,0,buf)
  GLES20.glUniformMatrix4fv(uMvp,1,false,mvp,0);GLES20.glUniform4f(uColor,r,g,b,a)
  if(a<1f){GLES20.glEnable(GLES20.GL_BLEND);GLES20.glBlendFunc(GLES20.GL_SRC_ALPHA,GLES20.GL_ONE_MINUS_SRC_ALPHA)}
  GLES20.glDrawArrays(GLES20.GL_TRIANGLES,0,count)
  if(a<1f)GLES20.glDisable(GLES20.GL_BLEND);GLES20.glDisableVertexAttribArray(aPos)
 }
 private fun link(vs:String,fs:String):Int{
  fun compile(type:Int,src:String):Int{val s=GLES20.glCreateShader(type);GLES20.glShaderSource(s,src);GLES20.glCompileShader(s);return s}
  val v=compile(GLES20.GL_VERTEX_SHADER,vs);val f=compile(GLES20.GL_FRAGMENT_SHADER,fs);val p=GLES20.glCreateProgram();GLES20.glAttachShader(p,v);GLES20.glAttachShader(p,f);GLES20.glLinkProgram(p);return p
 }
 private fun buffer(a:FloatArray):FloatBuffer=ByteBuffer.allocateDirect(a.size*4).order(ByteOrder.nativeOrder()).asFloatBuffer().apply{put(a);position(0)}
 private fun point(r:Float,s:Float):List<Float>{val lat=(r-.5f)*Math.PI;val lon=s*Math.PI*2;val c=cos(lat).toFloat();return listOf(cos(lon).toFloat()*c,sin(lat).toFloat(),sin(lon).toFloat()*c)}
 private fun newFish(x:Float,y:Float,z:Float)=Fish(x,y,z,.55f+random.nextFloat()*.7f,.6f+random.nextFloat()*1.5f,random.nextFloat()*6f)
 private fun distance(x:Float,y:Float,z:Float,xx:Float,yy:Float,zz:Float)=sqrt((x-xx)*(x-xx)+(y-yy)*(y-yy)+(z-zz)*(z-zz))
}