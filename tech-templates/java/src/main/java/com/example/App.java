package com.example;

public class App {
    public static void main(String[] args) {
        System.out.println("Hello, world from Java!");
        int result = add(2, 3);
        System.out.println("The result of adding 2 and 3 is: " + result);
    }

    public static int add(int a, int b) {
        return a + b;
    }
}
