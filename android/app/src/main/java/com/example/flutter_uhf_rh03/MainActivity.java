package com.example.flutter_uhf_rh03;

import android.os.Message;
import android.text.TextUtils;
import android.view.KeyEvent;
import android.util.Log;

import androidx.annotation.NonNull;

import android.os.Handler;
import android.os.Looper;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;

import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.xlzn.hcpda.uhf.UHFReader;
import com.xlzn.hcpda.uhf.entity.UHFReaderResult;
import com.xlzn.hcpda.uhf.entity.UHFTagEntity;
import com.xlzn.hcpda.uhf.interfaces.OnInventoryDataListener;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.EventChannel.EventSink;
import io.flutter.plugin.common.EventChannel.StreamHandler;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;

import io.flutter.plugins.Reader.ReaderRH03;
import io.flutter.plugins.Reader.Result;
import io.flutter.plugins.Reader.NullableResult;
import io.flutter.plugins.Reader.InventoryResult;


public class MainActivity extends FlutterActivity {
    private static final String TAG = "MainActivity";
    private static UHFReader uhfReader = new UHFReader();

    private BinaryMessenger messenger;

    private EventChannel inventoryEventChannel;
    private EventSink inventoryEventSink;

    private EventChannel fireButtonEventChannel;
    private EventSink fireButtonEventSink;

    private static final Set<Integer> VALID_KEYS = new HashSet<>(Arrays.asList(0, 11, 293, 290, 287, 286));

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        Log.d(TAG, "configureFlutterEngine");

        String packageName = getApplicationContext().getPackageName();
        messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        // Set up Pigeon-generated Reader
        ReaderRH03.setUp(messenger, new ReaderRH03Handler());

        uhfReader.setOnInventoryDataListener(new InventoryListener());

        inventoryEventChannel = new EventChannel(messenger, packageName + "/inventory_result");
        inventoryEventChannel.setStreamHandler(inventoryStreamHandler);

        // Set up EventChannel for fire button
        fireButtonEventChannel = new EventChannel(messenger, packageName + "/fire_button");
        fireButtonEventChannel.setStreamHandler(fireButtonStreamHandler);
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", false);
            fireButtonEventSink.success(keyData);
        }
        return super.onKeyUp(keyCode, event);
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", true);
            fireButtonEventSink.success(keyData);
        }
        return super.onKeyDown(keyCode, event);
    }

    // Handler class for Reader methods
    public static class ReaderRH03Handler implements ReaderRH03 {

        // Init - Init library variable (UHFReader) and check if connect to reader
        @Override
        public void init(@NonNull Result<Boolean> callback) {
            Log.d(TAG, "ReaderHandler.init");

            UHFReaderResult<Boolean> resultConnect = uhfReader.connect();

            if (resultConnect.getResultCode() != UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.error(new Exception("Unable to establish connection to reader."));
                return;
            }

            uhfReader.setDynamicTarget(0);
            callback.success(true);
        }

        @Override
        public void getPower(@NonNull NullableResult<Long> result) {
            UHFReaderResult<Integer> resultGetPower = uhfReader.getPower();
            if (resultGetPower.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS
                    && resultGetPower.getData() != null) {
                result.success((long) resultGetPower.getData());
                return;
            }

            result.error(new Exception("Failed to get reader power"));
        }

        @Override
        public void setPower(@NonNull Long power, @NonNull Result<Boolean> result) {
            uhfReader.setPower(Math.toIntExact(power));
            result.success(true);
        }

        @Override
        public void startInventory(@NonNull NullableResult<Boolean> result) {
            UHFReaderResult<Boolean> multiTagResult = uhfReader.startInventory();
            if (multiTagResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                result.success(true);
            } else {
                result.error(new Throwable("Can't start inventory."));
            }
        }

        @Override
        public void stopInventory(@NonNull NullableResult<Boolean> result) {
            UHFReaderResult<Boolean> stopResult = uhfReader.stopInventory();
            if (stopResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                result.success(true);
            } else {
                result.error(new Throwable("Can't stop inventory."));
            }
        }

        // Dispose, close the library variable
        @Override
        public void dispose(Result<Boolean> callback) {
            uhfReader.disConnect();
            callback.success(true);
        }
    }

    // StreamHandler for the inventory result
    private final StreamHandler inventoryStreamHandler = new StreamHandler() {
        @Override
        public void onListen(Object args, EventSink eventSink) {
            inventoryEventSink = new EventSinkWrapper(eventSink);
            Log.d(TAG, "inventoryStreamHandler.onListen");
        }

        @Override
        public void onCancel(Object args) {
            inventoryEventSink = null;
            Log.d(TAG, "inventoryStreamHandler.onCancel");
        }
    };

    // StreamHandler for the fire button
    private final StreamHandler fireButtonStreamHandler = new StreamHandler() {
        @Override
        public void onListen(Object args, EventSink eventSink) {
            fireButtonEventSink = new EventSinkWrapper(eventSink);
            Log.d(TAG, "fireButtonStreamHandler.onListen");
        }

        @Override
        public void onCancel(Object args) {
            fireButtonEventSink = null;
            Log.d(TAG, "fireButtonStreamHandler.onCancel");
        }
    };

    // Wrapper for EventSink to ensure execution on the main thread
    private static class EventSinkWrapper implements EventSink {
        private final EventSink eventSink;
        private final Handler handler = new Handler(Looper.getMainLooper());

        EventSinkWrapper(EventSink eventSink) {
            this.eventSink = eventSink;
        }

        @Override
        public void success(Object result) {
            handler.post(() -> eventSink.success(result));
        }

        @Override
        public void error(@NonNull String errorCode, String errorMessage, Object errorDetails) {
            handler.post(() -> eventSink.error(errorCode, errorMessage, errorDetails));
        }

        @Override
        public void endOfStream() {
            handler.post(eventSink::endOfStream);
        }
    }

    public class InventoryListener implements OnInventoryDataListener {
        @Override
        public void onInventoryData(List<UHFTagEntity> tags) {
            if (tags != null && !tags.isEmpty()) {
                for (UHFTagEntity tag : tags) {
                    if (TextUtils.isEmpty(tag.getEcpHex())) {
                        continue;
                    }
                    Map<String, Object> inventoryResult = new HashMap<>();
                    inventoryResult.put("epc", tag.getEcpHex());
                    inventoryResult.put("rssi", tag.getRssi());
                    inventoryEventSink.success(inventoryResult);
                }
            }
        }
    }

}
