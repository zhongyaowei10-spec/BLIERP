package com.jsh.erp.utils;

import com.jsh.erp.constants.OrderEnum;
import org.apache.ibatis.builder.xml.XMLMapperEntityResolver;
import org.apache.ibatis.mapping.BoundSql;
import org.apache.ibatis.parsing.XPathParser;
import org.apache.ibatis.scripting.xmltags.XMLLanguageDriver;
import org.apache.ibatis.session.Configuration;
import org.junit.Test;

import java.io.InputStream;
import java.util.*;
import static org.junit.Assert.*;

/** Exercises the real Mapper XML and OGNL without requiring a database. */
public class ReportSortingSqlTest {
    private Map<String, Object> parameters() {
        Map<String, Object> p = new HashMap<>();
        p.put("beginTime", "2026-01-01 00:00:00");
        p.put("endTime", "2026-12-31 23:59:59");
        p.put("depotList", Arrays.asList(1L, 2L));
        p.put("depotFList", Collections.singletonList(3L));
        p.put("categoryList", Collections.singletonList(4L));
        p.put("idList", Collections.singletonList(4L));
        p.put("creatorArray", new String[]{"5"});
        p.put("organArray", new String[]{"6"});
        p.put("forceFlag", true);
        p.put("inOutManageFlag", true);
        p.put("oId", 6);
        p.put("organizationId", 6L);
        p.put("type", "出库");
        p.put("subType", "调拨");
        p.put("number", "TEST");
        p.put("materialParam", "商品");
        p.put("creator", 5L);
        p.put("remark", "备注");
        p.put("position", "A");
        p.put("zeroStock", 0);
        p.put("offset", 20);
        p.put("rows", 10);
        return p;
    }

    private BoundSql render(String mapper, String method, Map<String, Object> p) throws Exception {
        try (InputStream input = getClass().getResourceAsStream("/mapper_xml/" + mapper + ".xml")) {
            assertNotNull(input);
            XPathParser parser = new XPathParser(input, true, null, new XMLMapperEntityResolver());
            return new XMLLanguageDriver().createSqlSource(new Configuration(),
                    parser.evalNode("/mapper/select[@id='" + method + "']"), Map.class).getBoundSql(p);
        }
    }

    private String sql(BoundSql bound) {
        return bound.getSql().replaceAll("\\s+", " ").trim();
    }

    private void checkSorts(String mapper, String method, String[][] fields, String defaultOrder) throws Exception {
        for (String[] field : fields) {
            for (OrderEnum direction : new OrderEnum[]{OrderEnum.ASC, OrderEnum.DESC}) {
                Map<String, Object> p = parameters();
                p.put("column", field[0]);
                p.put("order", direction);
                BoundSql bound = render(mapper, method, p);
                String text = sql(bound);
                assertTrue(text, text.contains("ORDER BY " + field[1] + " " + direction.name()));
                assertTrue(text, text.endsWith("limit ?,?"));
                int count = bound.getParameterMappings().size();
                assertEquals("offset", bound.getParameterMappings().get(count - 2).getProperty());
                assertEquals("rows", bound.getParameterMappings().get(count - 1).getProperty());
            }
        }
        Map<String, Object> p = parameters();
        p.put("column", "createTime");
        p.put("order", OrderEnum.ASC);
        String text = sql(render(mapper, method, p));
        assertTrue(text, text.contains("ORDER BY " + defaultOrder));
    }

    @Test
    public void detailSortsKeepFiltersAndPagination() throws Exception {
        checkSorts("DepotHeadMapperEx", "findInOutDetail", new String[][]{
                {"barCode", "me.bar_code"}, {"operNumber", "di.oper_number"},
                {"unitPrice", "di.unit_price"}, {"allPrice", "di.all_price"},
                {"taxMoney", "ifnull(di.tax_money,0)"}}, "dh.oper_time DESC, dh.number DESC, di.id DESC");
        Map<String, Object> p = parameters();
        p.put("column", "createTime");
        p.put("order", OrderEnum.DESC);
        String text = sql(render("DepotHeadMapperEx", "findInOutDetail", p));
        for (String condition : new String[]{"dh.organ_id = ?", "di.depot_id in", "dh.type=?",
                "dh.creator in", "dh.organ_id in", "m.category_id in", "dh.status = '1'",
                "dh.number like ?", "me.bar_code like ?", "dh.creator=?", "dh.remark like ?",
                "dh.sub_type!='调拨'", "ifnull(dh.delete_flag,'0') !='1'"}) {
            assertTrue("Missing filter: " + condition, text.contains(condition));
        }
    }

    @Test
    public void summarySortsHandleAggregateAliases() throws Exception {
        checkSorts("DepotHeadMapperEx", "findInOutMaterialCount", new String[][]{
                {"barCode", "barCode"}, {"numSum", "numSum"}, {"priceSum", "priceSum"}},
                "materialId DESC, barCode ASC");
    }

    @Test
    public void allocationSortsUseTypedDirection() throws Exception {
        checkSorts("DepotHeadMapperEx", "findAllocationDetail", new String[][]{
                {"barCode", "me.bar_code"}, {"operNumber", "di.oper_number"},
                {"unitPrice", "di.unit_price"}, {"allPrice", "di.all_price"}},
                "dh.oper_time DESC, dh.number DESC, di.id DESC");
    }

    @Test
    public void stockSortsHandleComputedColumns() throws Exception {
        checkSorts("MaterialMapperEx", "getListWithStock", new String[][]{
                {"mBarCode", "mBarCode"}, {"purchaseDecimal", "purchaseDecimal"},
                {"currentStock", "currentStock"}, {"currentStockPrice", "currentStockPrice"},
                {"currentWeight", "currentWeight"}}, "m.id DESC");
    }
}
