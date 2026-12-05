public class FalcoTest {
    public static void main(String[] args)
            throws Exception {

        System.out.println("Prueba Falco - Regla 6");

        Process process = new ProcessBuilder(
            "/bin/sh",
            "-c",
            "echo Proceso hijo inesperado de Java"
        ).inheritIO().start();

        process.waitFor();
    }
}
