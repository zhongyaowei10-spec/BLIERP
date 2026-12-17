package com.jsh.erp.utils;

import com.jsh.erp.constants.OrderEnum;
import java.util.Arrays;

/** Shared boundary validation for paginated, sortable reports. */
public final class ReportQueryValidator {
    private ReportQueryValidator() {
    }

    /** Returns an error message, or null when all query parameters are valid. */
    public static String validate(Integer currentPage, Integer pageSize, String column,
                                  String order, String... allowedColumns) {
        if (currentPage == null || pageSize == null || currentPage < 1
                || pageSize < 1 || pageSize > 100
                || ((long) currentPage - 1) * pageSize > Integer.MAX_VALUE) {
            return "分页查询参数错误";
        }
        if (!Arrays.asList(allowedColumns).contains(column)) {
            return "不允许的排序字段:" + column;
        }
        if (OrderEnum.convertStrToEnum(order) == OrderEnum.INVALIDORDER) {
            return "不允许的排序方向:" + order;
        }
        return null;
    }
}
