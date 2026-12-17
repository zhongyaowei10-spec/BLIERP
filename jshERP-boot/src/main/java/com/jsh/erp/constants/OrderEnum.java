package com.jsh.erp.constants;

public enum OrderEnum {
    ASC,
    DESC,
    INVALIDORDER;

    public static OrderEnum convertStrToEnum(String value) {
        if ("asc".equalsIgnoreCase(value)) {
            return ASC;
        }
        if ("desc".equalsIgnoreCase(value)) {
            return DESC;
        }
        return INVALIDORDER;
    }
}
