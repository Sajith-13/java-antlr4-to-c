public class ControlFlow {
    public static void main(String[] args) {
        int total = 0;
        for (int i = 1; i <= 5; i++) {
            total += i;
        }
        if (total == 15) {
            System.out.println("sum is 15");
        } else {
            System.out.println("unexpected sum");
        }
        System.out.println(total);
    }
}
