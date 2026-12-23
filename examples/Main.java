public class Main {
  public static void main(String[] args) {
    Dog myDog = new Dog();

    // Accessing parent class field and method
    myDog.name = "Buddy";
    myDog.eat();

    // Accessing child class method
    myDog.bark();
  }
}