package de.robv.android.xposed;

import java.lang.reflect.Field;
import java.util.Set;

public final class XposedHelpers {

    private XposedHelpers() {
    }

    public static Class<?> findClass(String className, ClassLoader classLoader) {
        throw new RuntimeException("stub");
    }

    public static Class<?> findClassIfExists(String className, ClassLoader classLoader) {
        throw new RuntimeException("stub");
    }

    public static Field findField(Class<?> clazz, String fieldName) {
        throw new RuntimeException("stub");
    }

    public static Object getObjectField(Object obj, String fieldName) {
        throw new RuntimeException("stub");
    }

    public static Object getStaticObjectField(Class<?> clazz, String fieldName) {
        throw new RuntimeException("stub");
    }

    public static void setObjectField(Object obj, String fieldName, Object value) {
        throw new RuntimeException("stub");
    }

    public static void setBooleanField(Object obj, String fieldName, boolean value) {
        throw new RuntimeException("stub");
    }

    public static Object callStaticMethod(Class<?> clazz, String methodName, Object... args) {
        throw new RuntimeException("stub");
    }

    public static Object callMethod(Object obj, String methodName, Object... args) {
        throw new RuntimeException("stub");
    }

    public static Set<XC_MethodHook.Unhook> findAndHookMethod(
            Class<?> clazz, String methodName, Object... parameterTypesAndCallback) {
        throw new RuntimeException("stub");
    }

    public static Set<XC_MethodHook.Unhook> findAndHookMethod(
            String className, ClassLoader classLoader, String methodName,
            Object... parameterTypesAndCallback) {
        throw new RuntimeException("stub");
    }

    public static XC_MethodHook.Unhook findAndHookConstructor(
            Class<?> clazz, Object... parameterTypesAndCallback) {
        throw new RuntimeException("stub");
    }
}
