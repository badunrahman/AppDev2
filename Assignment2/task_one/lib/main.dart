import 'package:flutter/material.dart';

final List<UserModel> g_users = [];

void main() {
  runApp(const MyApp());
}


// App Root

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pizza App',
      theme: ThemeData(

        primaryColor: Colors.purple,
        scaffoldBackgroundColor: const Color(0xFFE0F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        // Style for buttons
       elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        inputDecorationTheme: const InputDecorationTheme(
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.purple, width: 2),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          labelStyle: TextStyle(color: Colors.black54),
        ),
      ),
      //  Login Screen
      home: const LoginScreen(),
    );
  }
}


// Model for a User

class UserModel {
  final String userId;
  final String password;
  UserModel({required this.userId, required this.password});
}

// -----------------------------------------------------------------
// Model for a Pizza
// -----------------------------------------------------------------
class Pizza {
  final String name;
  final String image;
  final String description;
  Pizza({required this.name, required this.image, required this.description});
}


// Screen 1: Login Screen

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _login() {
    // Validate user id and password
    if (_formKey.currentState!.validate()) {
      final userId = _userIdController.text;
      final password = _passwordController.text;

      // Check if user exists in our global list
      final user = g_users.firstWhere(
            (u) => u.userId == userId && u.password == password,
        orElse: () => UserModel(userId: '', password: ''),
      );

      if (user.userId.isNotEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Successful! Welcome, $userId'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userId: user.userId),
          ),
        );
      } else {
        //  Show error message

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid UserID or Password. Please register first.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistrationScreen()),
    );
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pizza Pizza'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [


                Image.network(
                  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=1081',
                  width: 150,
                  height: 150,
                  errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.error, size: 150),
                ),


                const SizedBox(height: 40),
                TextFormField(
                  controller: _userIdController,
                  decoration: const InputDecoration(labelText: 'UserID'),
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a UserID' : null,
                ),



                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a password' : null,
                ),


                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _login,
                  child: const Text('Login'),
                ),


                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: _navigateToRegister,
                  child: const Text('REGISTER'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// Screen 2: Registration Screen

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _save() {
    if (_formKey.currentState!.validate()) {
      final userId = _userIdController.text;
      final password = _passwordController.text;

      // if user already exists
      bool userExists = g_users.any((u) => u.userId == userId);
      if (userExists) {
        //  scaffoldmessenger
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This UserID is already taken.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // add new user to our global list
      g_users.add(UserModel(userId: userId, password: password));

      //  success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration Successful! Please login.'),
          backgroundColor: Colors.green,
        ),
      );

      // navigate the home page to login
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('pizza pizza'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [


                const Text('Registration',
                    style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _userIdController,
                  decoration: const InputDecoration(labelText: 'User ID'),
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a UserID' : null,
                ),


                const SizedBox(height: 20),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),


                const SizedBox(height: 20),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration:
                  const InputDecoration(labelText: 'Confirm Password'),
                  obscureText: true,
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),


                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('SAVE'),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}


// Screen 3: Home Screen

class HomeScreen extends StatelessWidget {
  final String userId;
  const HomeScreen({super.key, required this.userId});


  Widget _buildPizzaCard(
      BuildContext context, {
        required String name,
        required String image,
        required String description,
      }) {
    return InkWell(

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PizzaDetailScreen(
              userId: userId,
              pizzaName: name,
              pizzaImage: image,

            ),
          ),
        );
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.error, size: 80),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final pizza1 = Pizza(
      name: 'Veg Pizza',
      image: 'https://images.unsplash.com/photo-1669895616443-5d21d5acc6e0?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=1025',
      description:
      '',
    );
    final pizza2 = Pizza(
      name: 'Pepperoni',
      image: 'https://images.unsplash.com/photo-1692737580547-b45bb4a02356?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=1215',
      description:
      '',
    );
    final pizza3 = Pizza(
      name: 'Margherita',
      image: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=1169',
      description:
      '.',
    );
    final pizza4 = Pizza(
      name: 'BBQ Chicken',
      image: 'https://plus.unsplash.com/premium_photo-1672498268734-0f41e888298d?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=774',
      description:
      '.',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Pizza'),
        automaticallyImplyLeading: false, // No back button
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pizzas',
                    style:
                    TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                Text(userId,
                    style:
                    const TextStyle(fontSize: 16, color: Colors.black54)),
              ],
            ),
            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // 2 items per row
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,

                children: [
                  _buildPizzaCard(
                    context,
                    name: pizza1.name,
                    image: pizza1.image,
                    description: pizza1.description,
                  ),
                  _buildPizzaCard(
                    context,
                    name: pizza2.name,
                    image: pizza2.image,
                    description: pizza2.description,
                  ),
                  _buildPizzaCard(
                    context,
                    name: pizza3.name,
                    image: pizza3.image,
                    description: pizza3.description,
                  ),
                  _buildPizzaCard(
                    context,
                    name: pizza4.name,
                    image: pizza4.image,
                    description: pizza4.description,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// Screen 4: Pizza Detail Screen

class PizzaDetailScreen extends StatefulWidget {
  final String userId;
  final String pizzaName;
  final String pizzaImage;
  const PizzaDetailScreen({
    super.key,
    required this.userId,
    required this.pizzaName,
    required this.pizzaImage,
  });

  @override
  State<PizzaDetailScreen> createState() => _PizzaDetailScreenState();
}

class _PizzaDetailScreenState extends State<PizzaDetailScreen> {

  final Map<String, double> _sizePrices = {
    'Small': 10.00,
    'Medium': 20.00,
    'Big': 30.00,
  };
  final Map<String, double> _toppingPrices = {
    'Small': 2.00,
    'Medium': 3.00,
    'Big': 5.00,
  };


  int _smallPizzaQty = 0;
  int _mediumPizzaQty = 0;
  int _bigPizzaQty = 0;
  int _smallToppingQty = 0;
  int _mediumToppingQty = 0;
  int _bigToppingQty = 0;

  double _totalCost = 0.00;

  // 7) The total cost
  void _calculateTotalCost() {
    double sizeCost = (_sizePrices['Small']! * _smallPizzaQty) +
        (_sizePrices['Medium']! * _mediumPizzaQty) +
        (_sizePrices['Big']! * _bigPizzaQty);

    double toppingCost = (_toppingPrices['Small']! * _smallToppingQty) +
        (_toppingPrices['Medium']! * _mediumToppingQty) +
        (_toppingPrices['Big']! * _bigToppingQty);

    setState(() {
      _totalCost = sizeCost + toppingCost;
    });
  }

  void _onOrder() {
    if (_totalCost <= 0) {
      // 9)  scaffoldmessenger
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add items to your order first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 8) Once the order button is clicked, display the price in new screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OrderConfirmationScreen(
          userId: widget.userId,
          totalCost: _totalCost,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        title: Text(widget.pizzaName),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
                child:
                Text(widget.userId, style: const TextStyle(fontSize: 16))),
          ),
        ],
      ),



      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [


            // 6) Picture, description
            Image.network(

              widget.pizzaImage,
              height: 200,
              width: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.error, size: 200),
            ),

            const SizedBox(height: 16),
            const Text(
              'Description for about 3 to 4 lines. This pizza is delicious, made with fresh ingredients.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),

            const Divider(height: 32, thickness: 1),


            _buildPriceRow('Size', 'Small', 'Medium', 'Big'),
            const SizedBox(height: 8),
            _buildPriceRow(
                'Price',
                '${_sizePrices['Small']!.toStringAsFixed(0)}CAD',
                '${_sizePrices['Medium']!.toStringAsFixed(0)}CAD',
                '${_sizePrices['Big']!.toStringAsFixed(0)}CAD'),
            const SizedBox(height: 8),


            _buildFullQuantityRow(
              'Quantity',
              _smallPizzaQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _smallPizzaQty = newQty;
                _calculateTotalCost();
              }),

              _mediumPizzaQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _mediumPizzaQty = newQty;
                _calculateTotalCost();
              }),

              _bigPizzaQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _bigPizzaQty = newQty;
                _calculateTotalCost();
              }),
            ),

            const Divider(height: 32, thickness: 1),



            _buildPriceRow(
                'Toppings',
                'Small 2 cad',
                'Medium 3 cad',
                'Big 5 cad'
            ),
            const SizedBox(height: 8),

            _buildFullQuantityRow(
              'Quantity',
              _smallToppingQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _smallToppingQty = newQty;
                _calculateTotalCost();
              }),
              _mediumToppingQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _mediumToppingQty = newQty;
                _calculateTotalCost();
              }),
              _bigToppingQty,
                  (newQty) => setState(() {
                if (newQty >= 0) _bigToppingQty = newQty;
                _calculateTotalCost();
              }),
            ),

            const Divider(height: 32, thickness: 1),

            // --- Total Cost ---
            Text(
              'Total cost',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            Text(
              '${_totalCost.toStringAsFixed(2)} CAD',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),


            ElevatedButton(
              onPressed: _onOrder,
              child: const Text('ORDER'),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildPriceRow(String label, String val1, String val2, String val3) {
    return Row(
      children: [
        Expanded(
            flex: 1,
            child: Text(label, style: const TextStyle(color: Colors.black54))),
        Expanded(
            flex: 1,
            child: Text(val1,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
            flex: 1,
            child: Text(val2,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
            flex: 1,
            child: Text(val3,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }


  Widget _buildFullQuantityRow(
      String label,
      int qty1,
      Function(int) onChanged1,
      int qty2,
      Function(int) onChanged2,
      int qty3,
      Function(int) onChanged3,
      ) {
    return Row(
      children: [
        Expanded(
            flex: 1,
            child: Text(label, style: const TextStyle(color: Colors.black54))),
        Expanded(
          flex: 1,
          child: QuantitySelector(
            quantity: qty1,
            onChanged: onChanged1,
          ),
        ),
        Expanded(
          flex: 1,
          child: QuantitySelector(
            quantity: qty2,
            onChanged: onChanged2,
          ),
        ),
        Expanded(
          flex: 1,
          child: QuantitySelector(
            quantity: qty3,
            onChanged: onChanged3,
          ),
        ),
      ],
    );
  }
}


// Screen 5: Order Confirmation Screen

class OrderConfirmationScreen extends StatelessWidget {
  final String userId;
  final double totalCost;
  const OrderConfirmationScreen({
    super.key,
    required this.userId,
    required this.totalCost,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
                child: Text(userId, style: const TextStyle(fontSize: 16))),
          ),
        ],
      ),


      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Your order has been processed',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),


              const SizedBox(height: 24),
              Text(
                'Please pay ${totalCost.toStringAsFixed(2)} CAD for confirmation',
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),


              const SizedBox(height: 48),

              ElevatedButton(
                onPressed: () {

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(userId: userId),
                    ),
                        (route) => false,
                  );
                },
                child: const Text('HOME'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class QuantitySelector extends StatelessWidget {
  final int quantity;
  final Function(int) onChanged;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decrease Button
        _buildSmallQuantityButton(
          Icons.remove,
              () => onChanged(quantity - 1),
        ),
        // Quantity Label
        SizedBox(
          width: 24,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        // Increase Button
        _buildSmallQuantityButton(
          Icons.add,
              () => onChanged(quantity + 1),
        ),
      ],
    );
  }

  
  Widget _buildSmallQuantityButton(IconData icon, VoidCallback onPressed) {
    return Container(
      width: 28,
      height: 28,
      color: Colors.purple,
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 14),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
      ),
    );
  }
}
