package lab;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class ApplicationTest {

    @Test
    void testProductos() {
        ProductoController controller = new ProductoController();

        assertEquals("producto-service", controller.getProductos().get("servicio"));
        assertEquals(1, controller.getProductos().get("id"));
    }
}
