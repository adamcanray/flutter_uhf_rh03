package com.example.flutter_uhf_rh03;

import android.os.Message;
import android.text.TextUtils;
import android.view.KeyEvent;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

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
import com.xlzn.hcpda.uhf.entity.SelectEntity;
import com.xlzn.hcpda.uhf.interfaces.OnInventoryDataListener;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.EventChannel.EventSink;
import io.flutter.plugin.common.EventChannel.StreamHandler;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugins.GeneratedPluginRegistrant;

import io.flutter.plugins.Reader.ReaderRH03;
import io.flutter.plugins.Reader.Result;
import io.flutter.plugins.Reader.NullableResult;
import io.flutter.plugins.Reader.InventoryResult;
import io.flutter.plugins.Reader.TagMemoryResult;


public class MainActivity extends FlutterActivity {
    private static final String TAG = "MainActivity";
    private static UHFReader uhfReader = new UHFReader();

    private BinaryMessenger messenger;
    private ReaderRH03Plugin readerPlugin;

    private EventChannel inventoryEventChannel;
    private EventSink inventoryEventSink;

    private EventChannel fireButtonEventChannel;
    private EventSink fireButtonEventSink;

    // Include additional hardware keys that could be the trigger button
    // Now including standard scan keys used by most devices
    private static final Set<Integer> VALID_KEYS = new HashSet<>(Arrays.asList(
            // Default device function keys and scan keys
            KeyEvent.KEYCODE_F1, KeyEvent.KEYCODE_F2, KeyEvent.KEYCODE_F3, KeyEvent.KEYCODE_F4,
            KeyEvent.KEYCODE_VOLUME_UP, KeyEvent.KEYCODE_VOLUME_DOWN,
            KeyEvent.KEYCODE_BUTTON_1, KeyEvent.KEYCODE_BUTTON_2, KeyEvent.KEYCODE_BUTTON_3,
            KeyEvent.KEYCODE_DPAD_CENTER, KeyEvent.KEYCODE_ENTER,
            // Common scan/trigger keys on handheld devices
            KeyEvent.KEYCODE_BUTTON_R1, KeyEvent.KEYCODE_BUTTON_R2,
            // Specific device key codes
            0, 11, 27, 66, 111, 139, 280, 287, 288, 289, 290, 291, 293, 294, 303, 304, 305, 577, 578
    ));

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        Log.d(TAG, "configureFlutterEngine");
        
        // Register all plugins
        GeneratedPluginRegistrant.registerWith(flutterEngine);

        String packageName = getApplicationContext().getPackageName();
        messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        // Create and manually register our plugin since it's not in GeneratedPluginRegistrant
        readerPlugin = new ReaderRH03Plugin();
        readerPlugin.onAttachedToEngine(flutterEngine.getDartExecutor().getBinaryMessenger(), packageName);

        // Set up Pigeon-generated Reader
        ReaderRH03.setUp(messenger, new ReaderRH03Handler());

        // Get the event channels from the plugin package
        inventoryEventChannel = new EventChannel(messenger, packageName + "/inventory_result");
        inventoryEventChannel.setStreamHandler(inventoryStreamHandler);

        // Set up EventChannel for fire button
        fireButtonEventChannel = new EventChannel(messenger, packageName + "/fire_button");
        fireButtonEventChannel.setStreamHandler(fireButtonStreamHandler);
        
        // Set up UHF Reader inventory listener
        uhfReader.setOnInventoryDataListener(new InventoryListener());
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        Log.d(TAG, "onKeyUp: keyCode=" + keyCode + ", repeat=" + event.getRepeatCount() + ", isValid=" + VALID_KEYS.contains(keyCode));
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", false);
            if (fireButtonEventSink != null) {
                fireButtonEventSink.success(keyData);
                Log.d(TAG, "Fire button UP event sent: " + keyCode);
            } else {
                Log.e(TAG, "Fire button event sink is null!");
            }
        }
        return super.onKeyUp(keyCode, event);
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        Log.d(TAG, "onKeyDown: keyCode=" + keyCode + ", repeat=" + event.getRepeatCount() + ", isValid=" + VALID_KEYS.contains(keyCode));
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", true);
            if (fireButtonEventSink != null) {
                fireButtonEventSink.success(keyData);
                Log.d(TAG, "Fire button DOWN event sent: " + keyCode);
            } else {
                Log.e(TAG, "Fire button event sink is null!");
            }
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

        // Get temperature
        @Override
        public void getTemperature(@NonNull NullableResult<Long> callback) {
            UHFReaderResult<Integer> result = uhfReader.getTemperature();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS 
                    && result.getData() != null) {
                callback.success((long) result.getData());
            } else {
                callback.success(null);
            }
        }

        // Get frequency region
        @Override
        public void getFrequencyRegion(@NonNull NullableResult<Long> callback) {
            UHFReaderResult<Integer> result = uhfReader.getFrequencyRegion();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS 
                    && result.getData() != null) {
                callback.success((long) result.getData());
            } else {
                callback.success(null);
            }
        }

        // Set frequency region
        @Override
        public void setFrequencyRegion(@NonNull Long region, @NonNull Result<Boolean> callback) {
            UHFReaderResult<Boolean> result = uhfReader.setFrequencyRegion(Math.toIntExact(region));
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Read tag
        @Override
        public void read(@NonNull String password, @NonNull Long memBank, @NonNull Long address, @NonNull Long wordCount, @Nullable String targetEpc, @NonNull Result<TagMemoryResult> callback) {
            // Create SelectEntity if targetEpc is provided
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                // TODO: Implement SelectEntity construction when needed
                // This would typically include creating a SelectEntity with the EPC
            }
            
            UHFReaderResult<String> result = uhfReader.read(
                password,
                Math.toIntExact(memBank),
                Math.toIntExact(address),
                Math.toIntExact(wordCount),
                selectEntity
            );
            
            TagMemoryResult.Builder builder = new TagMemoryResult.Builder();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                builder.setData(result.getData())
                       .setSuccess(true)
                       .setErrorMessage(null);
            } else {
                builder.setData(null)
                       .setSuccess(false)
                       .setErrorMessage("Failed to read tag data");
            }
            
            callback.success(builder.build());
        }

        // Write tag
        @Override
        public void write(@NonNull String password, @NonNull Long memBank, @NonNull Long address, @NonNull Long wordCount, @NonNull String data, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                // TODO: Implement SelectEntity construction when needed
                // This would typically include creating a SelectEntity with the EPC
            }
            
            UHFReaderResult<Boolean> result = uhfReader.write(
                password,
                Math.toIntExact(memBank),
                Math.toIntExact(address),
                Math.toIntExact(wordCount),
                data,
                selectEntity
            );
            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Lock tag
        @Override
        public void lock(@NonNull String password, @NonNull Long memBank, @NonNull Long lockAction, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                // TODO: Implement SelectEntity construction when needed
                // This would typically include creating a SelectEntity with the EPC
            }
            
            // Convert memBank and lockAction to the appropriate enums
            com.xlzn.hcpda.uhf.enums.LockMembankEnum membankEnum = 
                com.xlzn.hcpda.uhf.enums.LockMembankEnum.values()[Math.toIntExact(memBank)];
                
            com.xlzn.hcpda.uhf.enums.LockActionEnum actionEnum = 
                com.xlzn.hcpda.uhf.enums.LockActionEnum.values()[Math.toIntExact(lockAction)];
            
            UHFReaderResult<Boolean> result = uhfReader.lock(
                password,
                membankEnum,
                actionEnum,
                selectEntity
            );
            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Kill tag
        @Override
        public void kill(@NonNull String password, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                // TODO: Implement SelectEntity construction when needed
                // This would typically include creating a SelectEntity with the EPC
            }
            
            UHFReaderResult<Boolean> result = uhfReader.kill(
                password,
                selectEntity
            );
            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Dispose, close the library variable
        @Override
        public void dispose(@NonNull Result<Boolean> callback) {
            uhfReader.disConnect();
            callback.success(true);
        }
        
        // Implementation of setIsMoreTag method for large tag count optimization
        @Override
        public void setIsMoreTag(@NonNull Boolean isMoreTag, @NonNull Result<Boolean> callback) {
            try {
                // Call the native method to set the optimization flag
                uhfReader.setIsMoreTag(isMoreTag);
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting isMoreTag: " + e.getMessage(), e);
                callback.success(false);
            }
        }

        // Implementation of connect method
        @Override
        public void connect(Result<Boolean> callback) {
            try {
                // Connect to the UHF reader device
                UHFReaderResult<Boolean> result = uhfReader.connect();
                if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    callback.success(true);
                } else {
                    Log.e(TAG, "Error connecting to reader: " + result.getResultCode());
                    callback.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Exception connecting to reader: " + e.getMessage(), e);
                callback.success(false);
            }
        }

        // Implementation of disconnect method
        @Override
        public void disconnect(Result<Boolean> callback) {
            try {
                // Disconnect from the UHF reader device
                uhfReader.disConnect();
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error disconnecting from reader: " + e.getMessage(), e);
                callback.success(false);
            }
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
