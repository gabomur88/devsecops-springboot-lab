package lab;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class ApplicationTest {

    @Test
    void testPedidos() {
        PedidoController controller = new PedidoController();

        assertEquals("pedido-service", controller.getPedidos().get("servicio"));
        assertEquals(1, controller.getPedidos().get("id"));
    }
}
