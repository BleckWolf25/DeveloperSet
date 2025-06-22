fn main() {
    println!("Hello, world from Rust!");
    println!("This is a simple Rust program.");
    println!("You can modify this code to suit your needs.");
    println!("Press any key to exit.");

    // Wait for user input before exiting
    let mut input = String::new();
    std::io::stdin().read_line(&mut input).expect("Failed to read line");
    println!("You entered: {}", input.trim());
    println!("Exiting the program. Thanks for using DeveloperSet template!");

    // You can add more Rust code here to perform various tasks
}
