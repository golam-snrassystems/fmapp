package com.fm.lineman.utils;

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class MinFrequency<T>(
    var time: Long,
    val triggerSource: TriggerSource = TriggerSource.Value,
    var action: (T?)->Unit
){
    enum class TriggerSource{
        Value,
        Time
    }
    private var lastTime: Long = 0L
    private var lastValue: T? = null

    init {
        if(triggerSource == TriggerSource.Time){
            CoroutineScope(Dispatchers.IO).launch {
                action(lastValue)
            }
        }
    }

    fun update(value: T){
        lastValue = value
        if(lastTime==0L){
            lastTime = System.currentTimeMillis()
            if(triggerSource == TriggerSource.Value){
                action.invoke(lastValue)
            }
        }
        else{
            val now = System.currentTimeMillis()
            val dif = now - lastTime
            if(dif>=time){
                lastTime = now
                if(triggerSource == TriggerSource.Value){
                    action.invoke(lastValue)
                }
            }
        }
    }
}