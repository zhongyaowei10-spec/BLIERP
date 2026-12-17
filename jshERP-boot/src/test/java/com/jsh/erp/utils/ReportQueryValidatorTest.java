package com.jsh.erp.utils;

import com.jsh.erp.constants.OrderEnum;
import org.junit.Test;
import static org.junit.Assert.*;

public class ReportQueryValidatorTest {
    private String validate(Integer page, Integer size, String column, String order) {
        return ReportQueryValidator.validate(page, size, column, order, "createTime", "unitPrice");
    }

    @Test
    public void acceptsKnownFieldsAndCaseInsensitiveDirections() {
        assertNull(validate(1, 1, "createTime", "desc"));
        assertNull(validate(2, 100, "unitPrice", "ASC"));
        assertEquals(OrderEnum.DESC, OrderEnum.convertStrToEnum("DeSc"));
    }

    @Test
    public void rejectsInvalidPaginationAndOverflow() {
        assertNotNull(validate(0, 20, "createTime", "desc"));
        assertNotNull(validate(1, 0, "createTime", "desc"));
        assertNotNull(validate(1, 101, "createTime", "desc"));
        assertNotNull(validate(null, 20, "createTime", "desc"));
        assertNotNull(validate(1, null, "createTime", "desc"));
        assertNotNull(validate(Integer.MAX_VALUE, 100, "createTime", "desc"));
        assertNull(validate(Integer.MAX_VALUE, 1, "createTime", "desc"));
    }

    @Test
    public void rejectsUnknownFieldsAndSqlExpressions() {
        assertNotNull(validate(1, 20, "remark", "asc"));
        assertNotNull(validate(1, 20, "unitPrice desc, sleep(1)", "asc"));
        assertNotNull(validate(1, 20, "unitPrice", "asc; select 1"));
        assertNotNull(validate(1, 20, null, "asc"));
        assertNotNull(validate(1, 20, "unitPrice", null));
    }
}
