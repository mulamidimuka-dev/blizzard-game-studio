package com.blizzard.maw
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.opengl.GLSurfaceView
import android.view.MotionEvent
import android.view.View
import android.widget.FrameLayout
import kotlin.math.max
import kotlin.math.min

data class GameInput(@Volatile var steer:Float=0f,@Volatile var rise:Float=0f,@Volatile var bite:Boolean=false,@Volatile var boost:Boolean=false,@Volatile var sonar:Boolean=false)
class SeaGameView(c:Context):FrameLayout(c){
 private val input=GameInput()
 private val renderer=SeaRenderer(input)
 private val surface=GLSurfaceView(c).apply{setEGLContextClientVersion(2);setRenderer(renderer);renderMode=GLSurfaceView.RENDERMODE_CONTINUOUSLY}
 init{addView(surface,LayoutParams(-1,-1));addView(Hud(c,input,renderer),LayoutParams(-1,-1))}
 fun onResume()=surface.onResume()
 fun onPause()=surface.onPause()
}
private class Hud(c:Context,val input:GameInput,val game:SeaRenderer):View(c){
 private val p=Paint(3); private val white=Color.rgb(235,249,250)
 private val radius get()=width*.105f
 override fun onDraw(c:Canvas){
  val w=width.toFloat();val h=height.toFloat()
  p.color=0x99051B2A.toInt();p.style=Paint.Style.FILL;c.drawRoundRect(22f,20f,390f,124f,22f,22f,p)
  p.color=white;p.textSize=27f;p.typeface=android.graphics.Typeface.create("sans-serif-condensed",1);c.drawText("MAW OF THE ABYSS",46f,57f,p)
  p.textSize=19f;p.typeface=android.graphics.Typeface.DEFAULT;c.drawText("LV ${game.level}  •  ${game.food} prey  •  DEPTH ${game.depthMeters} m",46f,94f,p)
  p.color=0xAA041523.toInt();c.drawRoundRect(w*.40f,24f,w*.64f,78f,16f,16f,p)
  p.color=0xFF55D7CF.toInt();c.drawRoundRect(w*.41f,55f,w*(.41f+.22f*game.growthFraction),66f,6f,6f,p)
  p.color=0x6637D7E5;c.drawCircle(w*.20f,h*.79f,radius,p)
  p.color=0xAAE7FFFF.toInt();p.style=Paint.Style.STROKE;p.strokeWidth=4f;c.drawCircle(w*.20f,h*.79f,radius,p)
  p.style=Paint.Style.FILL;p.color=0xCCB7F7F3.toInt();c.drawCircle(w*(.20f+input.steer*.055f),h*(.79f-input.rise*.055f),radius*.30f,p)
  button(c,w*.78f,h*.80f,"BITE",0xFFEA7B5D.toInt());button(c,w*.90f,h*.64f,"BOOST",0xFF45BFD1.toInt());button(c,w*.64f,h*.82f,"SONAR",0xFF7C89E8.toInt())
 }
 private fun button(c:Canvas,x:Float,y:Float,t:String,col:Int){p.color=0xAA061B2B.toInt();c.drawCircle(x,y,width*.047f,p);p.color=col;c.drawCircle(x,y,width*.039f,p);p.color=Color.WHITE;p.textSize=17f;p.textAlign=Paint.Align.CENTER;p.typeface=android.graphics.Typeface.create("sans-serif-condensed",1);c.drawText(t,x,y+6f,p);p.textAlign=Paint.Align.LEFT}
 override fun onTouchEvent(e:MotionEvent):Boolean{
  val x=e.x;val y=e.y;val w=width.toFloat();val h=height.toFloat()
  when(e.actionMasked){
   MotionEvent.ACTION_DOWN,MotionEvent.ACTION_MOVE->{if(x<w*.48f&&y>h*.48f){input.steer=max(-1f,min(1f,(x-w*.20f)/max(1f,radius)));input.rise=max(-1f,min(1f,(h*.79f-y)/max(1f,radius)))}else{input.bite=x>w*.72f&&y>h*.69f;input.boost=x>w*.82f&&y<h*.76f;input.sonar=x in w*.55f..w*.72f&&y>h*.70f};invalidate();return true}
   MotionEvent.ACTION_UP,MotionEvent.ACTION_CANCEL->{input.steer=0f;input.rise=0f;input.bite=false;input.boost=false;input.sonar=false;invalidate();return true}
  };return true
 }
}